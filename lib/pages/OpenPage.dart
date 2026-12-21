import 'package:xournalpp/src/RecentSearch.dart';
import 'package:xournalpp/src/RecentProvider.dart';
import 'package:xournalpp/widgets/NotebookActions.dart';
import 'package:xournalpp/src/NotebookCache.dart';
import 'package:xournalpp/widgets/CachedNotebookDialogs.dart';
import 'package:xournalpp/widgets/CachedNotebookList.dart';
import 'dart:async';
import 'dart:convert';

import 'package:xournalpp/src/XppPickedFile.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xournalpp/generated/l10n.dart';
import 'package:xournalpp/widgets/Workspace.dart';
import 'package:xournalpp/widgets/StorageProviderLabel.dart';
import 'package:xournalpp/pages/CanvasPage.dart';
import 'package:xournalpp/src/XppFile.dart';
import 'package:xournalpp/src/RecentFiles.dart';
import 'package:xournalpp/src/NotebookStorage.dart';
import 'package:xournalpp/src/NextcloudManager.dart';
import 'package:xournalpp/src/NextcloudStorage.dart';
import 'package:xournalpp/src/GoogleDriveManager.dart';
import 'package:xournalpp/src/GoogleDriveStorage.dart';
import 'package:xournalpp/src/DraftRecovery.dart';
import 'package:xournalpp/src/globals.dart';
import 'package:xournalpp/widgets/DropFile.dart';
import 'package:xournalpp/widgets/LoadingFileDialog.dart';
import 'package:xournalpp/widgets/MainDrawer.dart';

class _StorageListing {
  const _StorageListing(this.folders, this.notebooks);
  final List<({String id, String name})> folders;
  final List<StoredNotebook> notebooks;
}

class OpenPage extends StatefulWidget {
  final dynamic initialExternalIntent;
  final NotebookStorage? initialStorage;

  const OpenPage({super.key, this.initialExternalIntent, this.initialStorage});

  @override
  _OpenPageState createState() => _OpenPageState();
}

class _OpenPageState extends State<OpenPage> with TickerProviderStateMixin {
  bool _loadedRecent = false;
  bool _sidebarExpanded = true;
  Set recentFiles = Set();
  final _recentSearchController = TextEditingController();
  String _recentQuery = '';
  String? _recentBackend;
  RecentSort _recentSort = RecentSort.recent;

  late AnimationController _animationController;
  StreamSubscription<List<SharedMediaFile>>? _mediaSubscription;

  @override
  void dispose() {
    _recentSearchController.dispose();
    NextcloudManager.changes.removeListener(_loadRecentFiles);
    GoogleDriveManager.changes.removeListener(_loadRecentFiles);
    RecentFiles.changes.removeListener(_loadRecentFiles);
    LocalNotebookStorage.changes.removeListener(_loadRecentFiles);
    _mediaSubscription?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 250),
      value: 0,
    )..addListener((() => setState(() {})));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.initialStorage != null) {
        unawaited(_showSavedNotebooks(initialBackend: widget.initialStorage));
      }
      if (widget.initialExternalIntent != null) {
        unawaited(receivedShareNotification(widget.initialExternalIntent));
      } else {
        afterFirstLayout(context);
        unawaited(_offerRecovery());
      }
    });

    NextcloudManager.changes.addListener(_loadRecentFiles);
    GoogleDriveManager.changes.addListener(_loadRecentFiles);
    RecentFiles.changes.addListener(_loadRecentFiles);
    LocalNotebookStorage.changes.addListener(_loadRecentFiles);
    unawaited(
      NextcloudManager.restore().catchError((Object error) {
        debugPrint('Could not restore Nextcloud: $error');
      }),
    );
    unawaited(
      GoogleDriveManager.restore().catchError((Object error) {
        debugPrint('Could not restore Google Drive: $error');
      }),
    );
    _loadRecentFiles();
    super.initState();
  }

  Future<void> _offerRecovery() async {
    if (kIsWeb) return;
    List<RecoveryDraft> drafts;
    try {
      drafts = await DraftRecovery.list();
    } catch (error) {
      debugPrint('Could not list recovery drafts: $error');
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(content: Text(S.of(context).recoveryLoadFailed)),
        );
      }
      return;
    }
    if (!mounted || drafts.isEmpty || ModalRoute.of(context)?.isCurrent != true)
      return;
    while (mounted && drafts.isNotEmpty) {
      final draft = drafts.last;
      final choice = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: Text(S.of(dialogContext).recoveryTitle),
          content: Text(
            S
                .of(dialogContext)
                .recoveryMessage(
                  '${draft.title ?? S.of(dialogContext).newDocument}'
                  '${draft.safRecoveryKind == 'original'
                      ? S.of(dialogContext).safOriginalCopy
                      : draft.safRecoveryKind == 'edited'
                      ? S.of(dialogContext).safEditedCopy
                      : ''}',
                ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(S.of(dialogContext).recoveryLater),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(S.of(dialogContext).recoveryDiscard),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(S.of(dialogContext).recoveryOpen),
            ),
          ],
        ),
      );
      if (!mounted || choice == null) return;
      if (!choice) {
        try {
          await DraftRecovery.remove(draft.id);
          drafts.removeLast();
        } catch (error) {
          debugPrint('Could not discard recovery draft: $error');
          return;
        }
        continue;
      }
      try {
        final file = await XppFile.fromXppPickedFile(
          XppPickedFile(
            draft.bytes,
            fileName: '${draft.title ?? 'Untitled'}.xopp',
          ),
          null,
          showMissingFileDialog,
        );
        file.title = draft.title;
        if (draft.backendId != null && draft.originalPath != null) {
          file.storageNotebook = StoredNotebook(
            backendId: draft.backendId!,
            id: draft.originalPath!,
            name: draft.title ?? 'Untitled',
          );
          file.storage = notebookStorageBackends
              .where((b) => b.id == draft.backendId)
              .firstOrNull;
          file.openedFromCache = draft.cachedOrigin || file.storage == null;
          await file.restoreCloudSourceDigest(draft.sourceDigest);
          file.cachedEdits = true;
          file.cachedPage = draft.page;
          try {
            final cached = await NotebookCache.instance.load(
              file.storageNotebook!,
            );
            if (cached != null) file.useCachedResources(cached);
          } catch (_) {
            /* Notebook recovery must not depend on its cache. */
          }
        }
        if (!mounted) return;
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => CanvasPage(
              file: file,
              initialPage: draft.page,
              recoveryDraftId: draft.id,
              recoveryOriginalPath: draft.originalPath,
            ),
          ),
        );
        if (!mounted) return;
        drafts = await DraftRecovery.list();
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${S.of(context).errorOpeningFile}$error')),
        );
        return;
      }
    }
  }

  int _recentLoadGeneration = 0;

  void _loadRecentFiles() {
    final generation = ++_recentLoadGeneration;
    () async {
      try {
        final prefs = await SharedPreferences.getInstance();
        final jsonData = prefs.getString(PreferencesKeys.kRecentFiles);
        final entries = jsonData == null
            ? <dynamic>[]
            : jsonDecode(jsonData) as List;
        final savedNames = <String, String>{};
        try {
          for (final notebook in await localNotebookStorage.list()) {
            savedNames[notebook.id] = notebook.name;
          }
        } catch (_) {
          // Recent files remain usable if the optional local index is damaged.
        }
        if (!mounted || generation != _recentLoadGeneration) return;
        recentFiles = entries.reversed.map((entry) {
          final file = Map<String, dynamic>.from(entry as Map);
          final path = file['path'] as String?;
          final name = file['name'] as String?;
          if (path != null &&
              name != null &&
              (file['backendId'] == null || file['backendId'] == 'local') &&
              path.startsWith('content://')) {
            final fallback = _externalFileName(path, null);
            final extension = fallback.lastIndexOf('.');
            final fallbackTitle = extension > 0
                ? fallback.substring(0, extension)
                : fallback;
            final saved = savedNames[path];
            if (saved != null &&
                saved.isNotEmpty &&
                (name == fallback || name == fallbackTitle)) {
              file['name'] = saved;
            }
          }
          return file;
        }).toSet();
        setState(() => _loadedRecent = true);
      } catch (_) {
        if (!mounted || generation != _recentLoadGeneration) return;
        setState(() => _loadedRecent = true);
      }
    }();
  }

  Future<String?> _savedLocalDisplayName(String path) async {
    if (!path.startsWith('content://')) return null;
    try {
      final notebooks = await localNotebookStorage.list();
      return notebooks
          .where((notebook) => notebook.id == path)
          .firstOrNull
          ?.name;
    } catch (_) {
      return null;
    }
  }

  void afterFirstLayout(BuildContext context) {
    if (defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }
    try {
      // For sharing images coming from outside the app while the app is in the memory
      _mediaSubscription = ReceiveSharingIntent.instance
          .getMediaStream()
          .listen(
            (List<SharedMediaFile> value) {
              if (mounted) unawaited(receivedShareNotification(value));
            },
            onError: (err) {
              print("getIntentDataStream error: $err");
            },
          );

      // For sharing images coming from outside the app while the app is closed
      ReceiveSharingIntent.instance
          .getInitialMedia()
          .then((List<SharedMediaFile> value) {
            if (mounted) return receivedShareNotification(value);
          })
          .catchError((e) {});
    } catch (e) {}
  }

  void _newNotebook() => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => CanvasPage(file: XppFile.empty(background: Colors.white)),
    ),
  );

  Future<void> _importPdf() async {
    try {
      final file = await runWithLoadingFileDialog(context, () async {
        final pdf = await XppPickedFile.importFromStorage(
          type: XppFilePickType.custom,
          fileExtension: 'pdf',
        );
        return XppFile.importPdf(pdf: pdf);
      });
      if (!context.mounted) return;
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (c) => CanvasPage(file: file)));
    } on XppFilePickerCancelled {
      // Closing the system picker is not an application error.
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${S.of(context).errorOpeningFile}$error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final files = selectRecentFiles(
      recentFiles.cast<Map>(),
      query: _recentQuery,
      backendId: _recentBackend,
      sort: _recentSort,
    );
    final media = MediaQuery.of(context);
    final persistentSidebar =
        media.orientation == Orientation.portrait &&
        media.size.shortestSide >= 600;
    void openStorage(NotebookStorage storage) {
      if (!persistentSidebar) Navigator.of(context).pop();
      _showSavedNotebooks(initialBackend: storage);
    }

    final sidebar = MainDrawer(
      persistent: persistentSidebar,
      home: true,
      onStorage: openStorage,
      onRecent: () {
        if (!persistentSidebar) Navigator.of(context).pop();
      },
    );
    return Scaffold(
      onDrawerChanged: (opened) =>
          _animationController.animateTo(opened ? 1 : 0),
      drawer: persistentSidebar ? null : sidebar,
      appBar: AppBar(
        title: const Text('Xournal++ Mobile'),
        actions: [
          if (!kIsWeb)
            IconButton(
              tooltip: S.of(context).cacheBrowse,
              icon: const Icon(Icons.offline_pin_outlined),
              onPressed: _showCachedNotebooks,
            ),
          IconButton(
            tooltip: S.of(context).savedNotebooks,
            icon: const Icon(Icons.folder_outlined),
            onPressed: _showSavedNotebooks,
          ),
        ],
        automaticallyImplyLeading: false,
        leading: persistentSidebar
            ? IconButton(
                tooltip: _sidebarExpanded
                    ? MaterialLocalizations.of(context).closeButtonTooltip
                    : S.of(context).openNavigation,
                icon: Icon(_sidebarExpanded ? Icons.menu_open : Icons.menu),
                onPressed: () =>
                    setState(() => _sidebarExpanded = !_sidebarExpanded),
              )
            : Builder(
                builder: (context) => IconButton(
                  tooltip: S.of(context).openNavigation,
                  icon: AnimatedIcon(
                    icon: AnimatedIcons.menu_arrow,
                    progress: _animationController,
                  ),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              ),
      ),
      body: Row(
        children: [
          if (persistentSidebar && _sidebarExpanded)
            SizedBox(width: 280, child: sidebar),
          Expanded(
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1240),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final padding = constraints.maxWidth < 600 ? 16.0 : 32.0;
                      final width = constraints.maxWidth - padding * 2;
                      final scale =
                          MediaQuery.textScalerOf(context).scale(14) / 14;
                      final columns =
                          (width /
                                  ((constraints.maxWidth < 600 ? 160 : 220) *
                                      scale))
                              .floor()
                              .clamp(1, 5);
                      return CustomScrollView(
                        slivers: [
                          SliverPadding(
                            padding: EdgeInsets.fromLTRB(
                              padding,
                              20,
                              padding,
                              24,
                            ),
                            sliver: SliverToBoxAdapter(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    S.of(context).workspaceTitle,
                                    style: TextStyle(
                                      fontSize: 30,
                                      fontWeight: FontWeight.w800,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    S.of(context).workspaceSubtitle,
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 28),
                                  WorkspaceActions(
                                    onNew: _newNotebook,
                                    onOpen: _openNotebook,
                                    onImport: _importPdf,
                                  ),
                                  if (kIsWeb) DropFile(),
                                  const SizedBox(height: 32),
                                  _recentHeader(width),
                                ],
                              ),
                            ),
                          ),
                          if (!_loadedRecent)
                            const SliverToBoxAdapter(
                              child: Center(child: CircularProgressIndicator()),
                            )
                          else if (recentFiles.isEmpty)
                            SliverToBoxAdapter(
                              child: EmptyDocumentsState(onNew: _newNotebook),
                            )
                          else if (files.isEmpty)
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(
                                  padding,
                                  8,
                                  padding,
                                  32,
                                ),
                                child: Column(
                                  children: [
                                    Text(S.of(context).recentNoMatches),
                                    TextButton(
                                      onPressed: _clearRecentControls,
                                      child: Text(
                                        S.of(context).recentClearFilters,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else
                            SliverPadding(
                              padding: EdgeInsets.fromLTRB(
                                padding,
                                0,
                                padding,
                                32,
                              ),
                              sliver: SliverGrid(
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: columns,
                                      crossAxisSpacing: 16,
                                      mainAxisSpacing: 16,
                                      mainAxisExtent: 184 + 112 * scale,
                                    ),
                                delegate: SliverChildBuilderDelegate(
                                  (context, index) =>
                                      _documentCard(files[index], context),
                                  childCount: files.length,
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> receivedShareNotification(dynamic data) async {
    if (data == null ||
        data is List && data.isEmpty ||
        lastIntentData == data ||
        data is List &&
            data.isNotEmpty &&
            lastIntentData is List &&
            lastIntentData.isNotEmpty &&
            data[0].path == lastIntentData[0].path)
      return;
    lastIntentData = data;
    if (data is String) {
      /// checking if we were redirected from the web site
      if (data.startsWith('http')) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(S.of(context).youveBeenRedirectedToTheLocalApp),
          ),
        );
        return;
      } else {
        /// seems to be an opened file
        /// ... which is awfully encoded as a content:// URI using the path as **queryComponent** instead of as **path** (why???)
        /// unfortunately, android needs to copy the file to our own app directory
        /// TODO: don't copy files we can directly read
        print(data);
        data = [SharedMediaFile(path: data, type: SharedMediaType.file)];
      }
    }
    if (data is Map) {
      final uri = data['uri']?.toString();
      if (uri == null || uri.isEmpty) return;
      final token =
          '$uri|${data['mimeType'] ?? ''}|${data['displayName'] ?? ''}';
      lastIntentData = token;
      await _openExternalFile(
        uri,
        mimeType: data['mimeType']?.toString(),
        displayName: data['displayName']?.toString(),
        writable: data['writable'] == true,
      );
      return;
    }
    if (data is List && data.isNotEmpty) {
      await _openExternalFile(data[0].path, mimeType: data[0].mimeType);
    } else {
      print('Unsupported runtimeType: ${data.runtimeType.toString()}');
    }
  }

  Future<void> _openExternalFile(
    String path, {
    String? mimeType,
    String? displayName,
    bool writable = true,
  }) async {
    bool _aborted = false;
    bool _dialogVisible = true;
    final name = _externalFileName(path, displayName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(S.of(context).openingFile),
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 24),
            Expanded(child: Text('${S.of(context).opening} $name ...')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              _dialogVisible = false;
              Navigator.of(context).pop();
            },
            child: Text(S.of(context).background),
          ),
          TextButton(
            onPressed: () {
              _dialogVisible = false;
              Navigator.of(context).pop();
              _aborted = true;
            },
            child: Text(S.of(context).abort),
          ),
        ],
      ),
    );

    try {
      final extension = _externalFileExtension(
        path,
        mimeType: mimeType,
        displayName: displayName,
      );
      final resolvedName = displayName != null && displayName.isNotEmpty
          ? displayName
          : await _savedLocalDisplayName(path);
      var pickedFile = await XppPickedFile.fromExternalPath(
        path: path,
        fileName: resolvedName,
        fileExtension: extension,
      );
      final XppFile file;
      final String? filePath;
      var initialPage = 0;
      if (extension == 'pdf') {
        if (!kIsWeb &&
            defaultTargetPlatform == TargetPlatform.android &&
            path.startsWith('content://')) {
          final persistentPath = await pickedFile.saveToPersistentPath();
          pickedFile = XppPickedFile(
            pickedFile.bytes,
            path: persistentPath,
            fileName: pickedFile.fileName,
            fileExtension: 'pdf',
          );
        }
        file = await XppFile.importPdf(pdf: pickedFile);
        filePath = null;
      } else {
        file = await XppFile.fromXppPickedFile(
          pickedFile,
          (percentage) => null,
          showMissingFileDialog,
        );
        filePath = writable ? pickedFile.path : null;
        if (filePath != null) {
          initialPage = await XppFile.lastOpenedPageForPath(filePath);
        }
      }
      if (_aborted || !context.mounted) {
        if (_aborted) lastIntentData = null;
        return;
      }
      if (_dialogVisible) Navigator.of(context, rootNavigator: true).pop();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => CanvasPage(
            file: file,
            filePath: filePath,
            initialPage: initialPage,
          ),
        ),
      );
    } catch (e) {
      lastIntentData = null;
      if (!context.mounted) return;
      if (_dialogVisible) Navigator.of(context, rootNavigator: true).pop();
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(S.of(context).errorOpeningFile),
          content: SelectableText(
            S.of(context).imVerySorryButICouldntReadTheFile +
                path +
                S.of(context).areYouSureIHaveThePermissionAndAreYou +
                '\n${e.toString()}',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Clipboard.setData(ClipboardData(text: e.toString())),
              child: Text(S.of(context).copyErrorMessage),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(S.of(context).okay),
            ),
          ],
        ),
      );
    }
  }

  String _externalFileName(String path, String? displayName) {
    if (displayName != null && displayName.isNotEmpty) return displayName;
    final decoded = _decodeFileInfoForDisplay(path);
    final lastSlash = decoded.lastIndexOf('/');
    return lastSlash < 0 ? decoded : decoded.substring(lastSlash + 1);
  }

  String _externalFileExtension(
    String path, {
    String? mimeType,
    String? displayName,
  }) {
    final name = _externalFileName(path, displayName).toLowerCase();
    if (name.endsWith('.pdf') ||
        mimeType == 'application/pdf' ||
        mimeType == 'application/x-pdf') {
      return 'pdf';
    }
    return 'xopp';
  }

  void _clearRecentControls() {
    _recentSearchController.clear();
    setState(() {
      _recentQuery = '';
      _recentBackend = null;
      _recentSort = RecentSort.recent;
    });
  }

  String _recentProviderName(String id, Map<String, String> savedLabels) {
    if (id == 'local') return S.of(context).localStorage;
    if (id == 'internal') return S.of(context).internalStorage;
    final backend = notebookStorageBackends
        .where((item) => item.id == id)
        .firstOrNull;
    final observed = recentProviderLabel(backend);
    final saved = savedLabels[id];
    final shortId = id.length > 8 ? id.substring(id.length - 8) : id;
    final availability = backend == null
        ? ' · ${S.of(context).recentProviderUnavailable}'
        : '';
    if (observed != null || saved != null)
      return '${observed ?? saved}$availability · $shortId';
    final kind = id.startsWith('gdrive:')
        ? 'Google Drive'
        : id.startsWith('nextcloud:')
        ? 'Nextcloud'
        : id;
    return '$kind$availability · $shortId';
  }

  Widget _recentHeader(double availableWidth) {
    final titleStyle = TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w800,
      color: Theme.of(context).colorScheme.onSurface,
    );
    final title = Text(S.of(context).workspaceRecents, style: titleStyle);
    if (!_loadedRecent || recentFiles.isEmpty) return title;

    final painter = TextPainter(
      text: TextSpan(text: S.of(context).workspaceRecents, style: titleStyle),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final inline = availableWidth >= painter.width + 16 + 280;
    painter.dispose();
    if (inline) {
      return Row(
        children: [
          title,
          const SizedBox(width: 16),
          Expanded(child: _recentControls()),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [title, const SizedBox(height: 12), _recentControls()],
    );
  }

  Widget _recentControls() {
    final providers = <String>{};
    final savedLabels = <String, String>{};
    for (final entry in recentFiles.cast<Map>()) {
      final rawId = entry['backendId'];
      final id = rawId is String ? rawId : 'local';
      providers.add(id);
      final label = entry['providerLabel'];
      if (label is String && label.isNotEmpty)
        savedLabels.putIfAbsent(id, () => label);
    }
    if (_recentBackend != null) providers.add(_recentBackend!);
    final baseLabels = {
      for (final id in providers) id: _recentProviderName(id, savedLabels),
    };
    final sorted = providers.toList()
      ..sort((a, b) {
        final order = baseLabels[a]!.toLowerCase().compareTo(
          baseLabels[b]!.toLowerCase(),
        );
        return order == 0 ? a.compareTo(b) : order;
      });
    final counts = <String, int>{};
    for (final id in sorted) {
      final label = baseLabels[id]!;
      counts[label] = (counts[label] ?? 0) + 1;
    }
    final occurrences = <String, int>{};
    final providerLabels = <String, String>{};
    for (final id in sorted) {
      final label = baseLabels[id]!;
      final occurrence = (occurrences[label] ?? 0) + 1;
      occurrences[label] = occurrence;
      providerLabels[id] = counts[label]! > 1 ? '$label #$occurrence' : label;
    }
    final labels = {
      RecentSort.recent: S.of(context).recentSortOpened,
      RecentSort.modifiedNewest: S.of(context).recentSortNewest,
      RecentSort.modifiedOldest: S.of(context).recentSortOldest,
      RecentSort.titleAscending: S.of(context).recentSortAZ,
      RecentSort.titleDescending: S.of(context).recentSortZA,
    };
    final search = TextField(
      controller: _recentSearchController,
      decoration: InputDecoration(
        labelText: S.of(context).recentSearch,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _recentQuery.isEmpty
            ? null
            : IconButton(
                tooltip: S.of(context).recentClearSearch,
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _recentSearchController.clear();
                  setState(() => _recentQuery = '');
                },
              ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
      ),
      onChanged: (value) => setState(() => _recentQuery = value),
    );
    final provider = DropdownButtonFormField<String>(
      initialValue: _recentBackend ?? '',
      isExpanded: true,
      itemHeight: null,
      selectedItemBuilder: (context) => [
        Text(
          S.of(context).recentAllProviders,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        for (final id in sorted)
          Text(
            providerLabels[id]!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
      decoration: InputDecoration(
        labelText: S.of(context).recentProviderFilter,
        border: const OutlineInputBorder(),
      ),
      items: [
        DropdownMenuItem(
          value: '',
          child: Text(
            S.of(context).recentAllProviders,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        for (final id in sorted)
          DropdownMenuItem(
            value: id,
            child: Tooltip(
              message: providerLabels[id]!,
              child: Text(
                providerLabels[id]!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
      ],
      onChanged: (value) => setState(
        () => _recentBackend = value == null || value.isEmpty ? null : value,
      ),
    );
    final sorting = DropdownButtonFormField<RecentSort>(
      initialValue: _recentSort,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: S.of(context).recentSortLabel,
        border: const OutlineInputBorder(),
      ),
      items: [
        for (final entry in labels.entries)
          DropdownMenuItem(
            value: entry.key,
            child: Text(
              entry.value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: (value) {
        if (value != null) setState(() => _recentSort = value);
      },
    );
    final active = _recentBackend != null || _recentSort != RecentSort.recent;
    return Row(
      children: [
        Expanded(child: search),
        const SizedBox(width: 8),
        MenuAnchor(
          menuChildren: [
            SizedBox(
              width: 260,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [provider, const SizedBox(height: 12), sorting],
                ),
              ),
            ),
          ],
          builder: (context, controller, child) => IconButton(
            tooltip: S.of(context).recentProviderFilter,
            icon: Badge(
              isLabelVisible: active,
              child: const Icon(Icons.filter_list),
            ),
            onPressed: () =>
                controller.isOpen ? controller.close() : controller.open(),
          ),
        ),
      ],
    );
  }

  Widget _documentCard(Map fileInfo, BuildContext context) {
    return DocumentCard(
      name: _decodeFileInfoForDisplay(fileInfo['name']),
      path: _decodeFileInfoForDisplay(fileInfo['path']),
      modified: _formatModifiedForDisplay(context, fileInfo['modified']),
      preview: fileInfo['preview']?.toString(),
      provider: switch (fileInfo['backendId'] as String?) {
        null || 'local' => S.of(context).localStorage,
        'internal' => S.of(context).internalStorage,
        final id when id.startsWith('nextcloud:') => 'Nextcloud',
        final id when id.startsWith('gdrive:') => 'Google Drive',
        final id => id,
      },
      providerIcon: storageIconForBackendId(fileInfo['backendId'] as String?),
      providerIconData: fileInfo['backendId'] == 'internal'
          ? Icons.inventory_2_outlined
          : null,
      onLongPress: () => _showNotebookMenu(fileInfo),
      onOpen: () async {
        try {
          final initialPage = _currentPageFromRecentFile(fileInfo);
          final file = await runWithLoadingFileDialog(context, () async {
            final backendId = fileInfo['backendId'] as String?;
            if (backendId != null && backendId != localNotebookStorage.id) {
              try {
                if (backendId.startsWith('nextcloud:'))
                  await NextcloudManager.restore();
                if (backendId.startsWith('gdrive:'))
                  await GoogleDriveManager.restore();
              } catch (_) {
                /* Cached fallback remains available without credentials. */
              }
              if (!context.mounted) throw StateError('Document owner disposed');
              final backend = notebookStorageBackends
                  .where((storage) => storage.id == backendId)
                  .firstOrNull;
              if (backend == null) {
                final cached = await offerCachedNotebook(
                  context,
                  StoredNotebook(
                    backendId: backendId,
                    id: fileInfo['path'],
                    name: fileInfo['name'],
                  ),
                );
                if (cached != null)
                  return XppFile.fromCachedNotebook(
                    cached,
                    null,
                    showMissingFileDialog,
                  );
                throw StateError(S.of(context).recentBackendUnavailable);
              }
              return XppFile.openStoredNotebook(
                backend,
                StoredNotebook(
                  backendId: backendId,
                  id: fileInfo['path'],
                  name: fileInfo['name'],
                ),
                showMissingFileDialog,
                onCacheError: _cacheFailed,
                onReadFailure: (_) => offerCachedNotebook(
                  context,
                  StoredNotebook(
                    backendId: backendId,
                    id: fileInfo['path'],
                    name: fileInfo['name'],
                  ),
                ),
              );
            }
            return XppFile.openStoredNotebook(
              localNotebookStorage,
              StoredNotebook(
                backendId: 'local',
                id: fileInfo['path'],
                name: fileInfo['name'],
              ),
              showMissingFileDialog,
              onCacheError: _cacheFailed,
              onReadFailure: (_) => offerCachedNotebook(
                context,
                StoredNotebook(
                  backendId: 'local',
                  id: fileInfo['path'],
                  name: fileInfo['name'],
                ),
              ),
            );
          });
          if (!context.mounted) return;
          file.recentFolderPath = fileInfo['readablePath'] is String
              ? fileInfo['readablePath'] as String
              : null;
          file.recentFileName = fileInfo['readableName'] is String
              ? fileInfo['readableName'] as String
              : null;
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => CanvasPage(
                file: file,
                filePath: fileInfo['path'],
                initialPage: initialPage,
              ),
            ),
          );
        } catch (e) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(S.of(context).errorOpeningFile + e.toString()),
            ),
          );
        }
      },
    );
  }

  void _cacheFailed() {
    if (mounted)
      ScaffoldMessenger.maybeOf(
        context,
      )?.showSnackBar(SnackBar(content: Text(S.of(context).cacheUpdateFailed)));
  }

  Future<void> _showCachedNotebooks() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(S.of(context).cacheBrowse)),
          body: CachedNotebookList(onOpen: _openCached),
        ),
      ),
    );
  }

  Future<void> _openCached(StoredNotebook notebook) async {
    try {
      final cached = await offerCachedNotebook(context, notebook);
      if (cached == null || !mounted) return;
      final backend = notebookStorageBackends
          .where((b) => b.id == notebook.backendId)
          .firstOrNull;
      final file = await runWithLoadingFileDialog(
        context,
        () =>
            XppFile.fromCachedNotebook(cached, backend, showMissingFileDialog),
      );
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CanvasPage(
            file: file,
            filePath: notebook.id,
            initialPage: cached.page,
          ),
        ),
      );
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(S.of(context).cacheUnavailable)));
    }
  }

  Future<void> _openNotebook() async {
    try {
      await NextcloudManager.restore();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${S.of(context).errorOpeningFile}$error')),
      );
    }
    try {
      await GoogleDriveManager.restore();
    } catch (error) {
      debugPrint('Could not restore Google Drive: $error');
    }
    if (!mounted) return;
    NotebookStorage? selected = defaultNotebookStorage;
    if (notebookStorageBackends.length > 1) {
      selected = await showDialog<NotebookStorage>(
        context: context,
        builder: (dialogContext) => SimpleDialog(
          title: Text(S.of(dialogContext).storageBackend),
          children: notebookStorageBackends
              .map(
                (backend) => SimpleDialogOption(
                  onPressed: () => Navigator.pop(dialogContext, backend),
                  child: StorageProviderLabel(
                    iconAsset: backend.iconAsset,
                    icon: backend == internalNotebookStorage
                        ? Icons.inventory_2_outlined
                        : null,
                    label: backend == internalNotebookStorage
                        ? S.of(dialogContext).internalStorage
                        : backend == localNotebookStorage
                        ? S.of(dialogContext).localStorage
                        : backend.id.startsWith('nextcloud:')
                        ? 'Nextcloud'
                        : backend is GoogleDriveStorage
                        ? 'Google Drive'
                        : backend.id,
                  ),
                ),
              )
              .toList(),
        ),
      );
    }
    if (!mounted || selected == null) return;
    if (selected == localNotebookStorage) {
      XppFile.openAndEdit(context: context);
    } else {
      await _showSavedNotebooks(initialBackend: selected);
    }
  }

  Future<void> _deleteInternalNotebook(
    BuildContext dialogContext,
    StoredNotebook notebook,
  ) async {
    try {
      await deleteNotebook(context, internalNotebookStorage, notebook);
    } catch (error) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _showSavedNotebooks({NotebookStorage? initialBackend}) async {
    NotebookStorage selected = initialBackend ?? defaultNotebookStorage;
    var folder = <String>[];
    var folderNames = <String>[];
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(S.of(context).savedNotebooks),
          content: SizedBox(
            width: 800,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButton<NotebookStorage>(
                  value: selected,
                  isExpanded: true,
                  items: notebookStorageBackends
                      .map(
                        (backend) => DropdownMenuItem(
                          value: backend,
                          child: StorageProviderLabel(
                            iconAsset: backend.iconAsset,
                            icon: backend == internalNotebookStorage
                                ? Icons.inventory_2_outlined
                                : null,
                            label: backend == internalNotebookStorage
                                ? S.of(context).internalStorage
                                : backend == localNotebookStorage
                                ? S.of(context).localStorage
                                : backend.id.startsWith('nextcloud:')
                                ? 'Nextcloud'
                                : backend is GoogleDriveStorage
                                ? 'Google Drive'
                                : backend.id,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (backend) {
                    if (backend != null)
                      setDialogState(() {
                        selected = backend;
                        folder = [];
                        folderNames = [];
                      });
                  },
                ),
                Flexible(
                  child: ListenableBuilder(
                    listenable: Listenable.merge([
                      LocalNotebookStorage.changes,
                      InternalNotebookStorage.changes,
                    ]),
                    builder: (context, _) => FutureBuilder<_StorageListing>(
                      key: ValueKey('${selected.id}:${jsonEncode(folder)}'),
                      future: selected is NextcloudStorage
                          ? (selected as NextcloudStorage)
                                .listFolder(folder)
                                .then(
                                  (result) => _StorageListing(
                                    result.folders
                                        .map((name) => (id: name, name: name))
                                        .toList(),
                                    result.notebooks,
                                  ),
                                )
                          : selected is GoogleDriveStorage
                          ? (selected as GoogleDriveStorage)
                                .listFolder(
                                  folder.isEmpty
                                      ? (selected as GoogleDriveStorage)
                                            .folderId
                                      : folder.last,
                                )
                                .then(
                                  (result) => _StorageListing(
                                    result.folders
                                        .map(
                                          (item) =>
                                              (id: item.id, name: item.name),
                                        )
                                        .toList(),
                                    result.notebooks,
                                  ),
                                )
                          : selected.list().then(
                              (items) => _StorageListing(
                                const [],
                                items.reversed.toList(),
                              ),
                            ),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return CachedNotebookList(
                            error: snapshot.error,
                            backendId: selected.id,
                            onOpen: (entry) {
                              Navigator.of(dialogContext).pop();
                              _openCached(entry);
                            },
                          );
                        }
                        if (!snapshot.hasData)
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        final entries = snapshot.data!.notebooks;
                        final folders = snapshot.data!.folders;
                        if (entries.isEmpty &&
                            folders.isEmpty &&
                            folder.isEmpty)
                          return Text(S.of(context).noSavedNotebooks);
                        final itemCount =
                            entries.length +
                            folders.length +
                            (folder.isEmpty ? 0 : 1);
                        Widget buildItem(BuildContext context, int index) {
                          if (folder.isNotEmpty) {
                            if (index == 0)
                              return ListTile(
                                leading: const Icon(Icons.arrow_upward),
                                title: Text(
                                  S.of(context).nextcloudParentFolder,
                                ),
                                onTap: () => setDialogState(() {
                                  folder = folder.sublist(0, folder.length - 1);
                                  folderNames = folderNames.sublist(
                                    0,
                                    folderNames.length - 1,
                                  );
                                }),
                              );
                            index--;
                          }
                          if (index < folders.length) {
                            final item = folders[index];
                            return ListTile(
                              leading: const Icon(
                                Icons.folder_outlined,
                                size: 36,
                              ),
                              title: Text(
                                item.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onTap: () => setDialogState(() {
                                folder = [...folder, item.id];
                                folderNames = [...folderNames, item.name];
                              }),
                            );
                          }
                          final entry = entries[index - folders.length];
                          return ListTile(
                            leading: selected == localNotebookStorage
                                ? null
                                : const Icon(
                                    Icons.description_outlined,
                                    size: 36,
                                  ),
                            title: Text(
                              entry.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: entry.modified == null
                                ? null
                                : Text(
                                    _formatModifiedForDisplay(
                                      context,
                                      entry.modified!.toIso8601String(),
                                    ),
                                    style: const TextStyle(fontSize: 12),
                                  ),
                            trailing: selected == internalNotebookStorage
                                ? IconButton(
                                    tooltip: S.of(context).internalDelete,
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () =>
                                        _deleteInternalNotebook(context, entry),
                                  )
                                : selected != localNotebookStorage
                                ? null
                                : IconButton(
                                    tooltip: S.of(context).removeSavedNotebook,
                                    icon: const Icon(
                                      Icons.remove_circle_outline,
                                    ),
                                    onPressed: () async {
                                      try {
                                        await selected.forget(entry);
                                      } catch (error) {
                                        if (context.mounted)
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(error.toString()),
                                            ),
                                          );
                                      }
                                    },
                                  ),
                            onTap: () async {
                              final backend = selected;
                              if (!dialogContext.mounted ||
                                  !this.context.mounted)
                                return;
                              Navigator.of(dialogContext).pop();
                              try {
                                final file = await runWithLoadingFileDialog(
                                  this.context,
                                  () => XppFile.openStoredNotebook(
                                    backend,
                                    entry,
                                    showMissingFileDialog,
                                    onCacheError: _cacheFailed,
                                    onReadFailure: (_) => offerCachedNotebook(
                                      this.context,
                                      entry,
                                    ),
                                  ),
                                );
                                if (!this.context.mounted) return;
                                if (backend is GoogleDriveStorage ||
                                    backend is NextcloudStorage) {
                                  file.recentFolderPath = recentFolderPathFor(
                                    backend,
                                    folderNames,
                                  );
                                  // Drive listings strip exactly one .xopp suffix.
                                  // Restore that suffix even if the remaining
                                  // title itself ends in .xopp.
                                  file.recentFileName =
                                      backend is GoogleDriveStorage
                                      ? '${entry.name}.xopp'
                                      : recentKnownFileName(backend, entry);
                                }
                                await Navigator.of(this.context).push(
                                  MaterialPageRoute(
                                    builder: (_) => CanvasPage(
                                      file: file,
                                      filePath: entry.id,
                                    ),
                                  ),
                                );
                              } catch (error) {
                                if (this.context.mounted)
                                  ScaffoldMessenger.of(
                                    this.context,
                                  ).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '${S.of(this.context).errorOpeningFile}$error',
                                      ),
                                    ),
                                  );
                              }
                            },
                          );
                        }

                        if (selected == localNotebookStorage ||
                            selected == internalNotebookStorage) {
                          return ListView.builder(
                            shrinkWrap: true,
                            itemCount: itemCount,
                            itemBuilder: buildItem,
                          );
                        }
                        return LayoutBuilder(
                          builder: (context, constraints) {
                            final columns = constraints.maxWidth < 500
                                ? 1
                                : (constraints.maxWidth / 250).floor().clamp(
                                    2,
                                    4,
                                  );
                            final scale =
                                MediaQuery.textScalerOf(context).scale(14) / 14;
                            return GridView.builder(
                              shrinkWrap: true,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: columns,
                                    mainAxisExtent:
                                        90 + 36 * (scale - 1).clamp(0, 3),
                                  ),
                              itemCount: itemCount,
                              itemBuilder: buildItem,
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(S.of(context).close),
            ),
          ],
        ),
      ),
    );
  }

  String _decodeFileInfoForDisplay(Object? value) {
    final text = value?.toString() ?? '';
    try {
      return Uri.decodeFull(text);
    } on FormatException {
      return text;
    } on ArgumentError {
      return text;
    }
  }

  String _formatModifiedForDisplay(BuildContext context, Object? value) {
    if (value == null) return '';

    final modified = DateTime.tryParse(value.toString())?.toLocal();
    if (modified == null) return '';

    final locale = Localizations.localeOf(context).toString();
    return S
        .of(context)
        .workspaceModified(DateFormat.yMd(locale).add_Hm().format(modified));
  }

  int _currentPageFromRecentFile(Map fileInfo) {
    final page = fileInfo['currentPage'];
    if (page is int) return page < 0 ? 0 : page;
    return int.tryParse(page?.toString() ?? '') ?? 0;
  }

  bool _notebookActionBusy = false;

  Future<void> _showNotebookMenu(Map info) async {
    if (_notebookActionBusy) return;
    _notebookActionBusy = true;
    try {
      final backendId = info['backendId'] as String? ?? 'local';
      // Account restoration can fail offline. Forget remains available.
      try {
        if (backendId.startsWith('nextcloud:'))
          await NextcloudManager.restore();
        if (backendId.startsWith('gdrive:')) await GoogleDriveManager.restore();
      } catch (_) {}
      if (!mounted) return;
      final storage = notebookStorageBackends
          .where((item) => item.id == backendId)
          .firstOrNull;
      final notebook = StoredNotebook(
        backendId: backendId,
        id: info['path'] as String,
        name: info['name'] as String,
      );
      final deletable =
          !kIsWeb &&
          storage is NotebookDeletion &&
          (storage as NotebookDeletion).canDelete(notebook);
      final transferable = canTransferNotebook(storage, notebook);
      final action = await showModalBottomSheet<String>(
        context: context,
        builder: (context) => SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: Text(S.of(context).internalDelete),
                  enabled: deletable,
                  subtitle: deletable
                      ? null
                      : Text(S.of(context).notebookActionUnavailable),
                  onTap: () => Navigator.pop(context, 'delete'),
                ),
                ListTile(
                  title: Text(S.of(context).renameNotebook),
                  enabled: transferable,
                  subtitle: transferable
                      ? null
                      : Text(S.of(context).notebookActionUnavailable),
                  onTap: () => Navigator.pop(context, 'rename'),
                ),
                ListTile(
                  title: Text(S.of(context).moveTo),
                  enabled: transferable,
                  subtitle: transferable
                      ? null
                      : Text(S.of(context).notebookActionUnavailable),
                  onTap: () => Navigator.pop(context, 'move'),
                ),
                ListTile(
                  title: Text(S.of(context).forgetRecent),
                  onTap: () => Navigator.pop(context, 'forget'),
                ),
              ],
            ),
          ),
        ),
      );
      if (!mounted || action == null) return;
      if (action == 'forget') {
        await RecentFiles.forget(notebook.id, backendId: backendId);
      } else if (action == 'delete') {
        await deleteNotebook(context, storage!, notebook);
      } else {
        // Transfer only a fresh original; never offer cached fallback here.
        final file = await runWithLoadingFileDialog(
          context,
          () => XppFile.openStoredNotebook(
            storage!,
            notebook,
            showMissingFileDialog,
          ),
        );
        if (!mounted) return;
        file.recentFolderPath = info['readablePath'] is String
            ? info['readablePath'] as String
            : null;
        file.recentFileName = info['readableName'] is String
            ? info['readableName'] as String
            : null;
        final result = await transferNotebook(
          context,
          file,
          rename: action == 'rename',
        );
        if (result == null) return;
        if (result.notebook != null)
          await rememberTransferredNotebook(
            file,
            page: _currentPageFromRecentFile(info),
          );
        if (mounted) showTransferResult(context, result, storage!, notebook);
      }
    } catch (error) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      _notebookActionBusy = false;
    }
  }
}

final Map<(BuildContext, String?), Future<XppPickedFile>>
_missingFileSelections = {};

Future<XppPickedFile> showMissingFileDialog(
  BuildContext context,
  String? path,
) async {
  if (!context.mounted) throw StateError('PDF recovery owner was disposed.');
  final cacheKey = (context, path);
  final existingSelection = _missingFileSelections[cacheKey];
  if (existingSelection != null) return existingSelection;

  late Future<XppPickedFile> selection;
  selection = _resolveMissingPdfFile(context, path).whenComplete(() {
    if (identical(_missingFileSelections[cacheKey], selection)) {
      _missingFileSelections.remove(cacheKey);
    }
  });
  _missingFileSelections[cacheKey] = selection;
  return selection;
}

Future<XppPickedFile> _resolveMissingPdfFile(
  BuildContext context,
  String? path,
) async {
  final mappedPath = await _mappedMissingPdfPath(path);
  if (!context.mounted) throw StateError('PDF recovery owner was disposed.');
  if (mappedPath != null) {
    try {
      return await XppPickedFile.fromInternalPath(path: mappedPath);
    } catch (_) {
      await _forgetMissingPdfMapping(path);
    }
  }

  final file = await _pickMissingPdfFile(context, path);
  if (!context.mounted) throw StateError('PDF recovery owner was disposed.');
  await _rememberMissingPdfMapping(path, file.path);
  return file;
}

Future<XppPickedFile> _pickMissingPdfFile(
  BuildContext context,
  String? path,
) async {
  if (!context.mounted) throw StateError('PDF recovery owner was disposed.');
  final shouldPick = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(S.of(context).errorLoadingFile),
      content: Text(
        path == null
            ? S.of(context).couldNotFindBackgroundPdfSelectNewOne
            : '${S.of(context).couldNotFindBackgroundPdfSelectNewOne}\n$path',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(S.of(context).cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(S.of(context).open),
        ),
      ],
    ),
  );

  if (shouldPick != true) {
    throw UnsupportedError('Missing PDF file was not selected.');
  }

  if (!context.mounted) throw StateError('PDF recovery owner was disposed.');

  return XppPickedFile.importFromStorage(
    type: XppFilePickType.custom,
    fileExtension: 'pdf',
  );
}

Future<String?> _mappedMissingPdfPath(String? path) async {
  if (path == null || path.isEmpty) return null;
  final prefs = await SharedPreferences.getInstance();
  final mappings = _missingPdfMappingsFromPrefs(prefs);
  return mappings[path];
}

Future<void> _rememberMissingPdfMapping(
  String? originalPath,
  String? replacementPath,
) async {
  if (originalPath == null ||
      originalPath.isEmpty ||
      replacementPath == null ||
      replacementPath.isEmpty) {
    return;
  }

  final prefs = await SharedPreferences.getInstance();
  final mappings = _missingPdfMappingsFromPrefs(prefs);
  mappings[originalPath] = replacementPath;
  await prefs.setString(
    PreferencesKeys.kMissingPdfFileMappings,
    jsonEncode(mappings),
  );
}

Future<void> _forgetMissingPdfMapping(String? originalPath) async {
  if (originalPath == null || originalPath.isEmpty) return;

  final prefs = await SharedPreferences.getInstance();
  final mappings = _missingPdfMappingsFromPrefs(prefs);
  if (mappings.remove(originalPath) == null) return;
  await prefs.setString(
    PreferencesKeys.kMissingPdfFileMappings,
    jsonEncode(mappings),
  );
}

Map<String, String> _missingPdfMappingsFromPrefs(SharedPreferences prefs) {
  final jsonData = prefs.getString(PreferencesKeys.kMissingPdfFileMappings);
  if (jsonData == null || jsonData.isEmpty) return {};

  try {
    final decoded = jsonDecode(jsonData);
    if (decoded is! Map) return {};
    return decoded.map(
      (key, value) => MapEntry(key.toString(), value.toString()),
    );
  } catch (_) {
    return {};
  }
}
