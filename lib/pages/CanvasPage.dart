import 'package:xournalpp/widgets/PinchIntent.dart';
import 'package:xournalpp/widgets/StylusInputPolicy.dart';
import 'package:xournalpp/src/RecentProvider.dart';
import 'package:xournalpp/widgets/NotebookActions.dart';
import 'package:xournalpp/src/NotebookCache.dart';
import 'package:xournalpp/widgets/CachedNotebookDialogs.dart';

import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:xournalpp/src/ContentSpatialIndex.dart';
import 'package:xournalpp/src/PageGeometry.dart';
import 'package:xournalpp/src/AnnotationMargins.dart';
import 'package:xournalpp/widgets/AnnotationMarginsDialog.dart';
import 'package:xournalpp/pages/OpenPage.dart' show showMissingFileDialog;
import 'package:xournalpp/layer_contents/XppStroke.dart';

import 'package:xournalpp/src/XppPickedFile.dart';
import 'package:xournalpp/src/RecentFiles.dart';
import 'package:xournalpp/src/NotebookStorage.dart';
import 'package:xournalpp/widgets/CloudSaveFolderDialog.dart';
import 'package:xournalpp/src/NextcloudStorage.dart';
import 'package:xournalpp/src/GoogleDriveStorage.dart';
import 'package:xournalpp/src/DraftRecovery.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import 'package:xournalpp/src/TransparentImage.dart';
import 'package:xournalpp/generated/l10n.dart';
import 'package:xournalpp/src/PdfBackgroundRenderService.dart';
import 'package:xournalpp/src/PdfExporter.dart';
import 'package:xournalpp/src/PdfImage.dart';
import 'package:xournalpp/src/XppBackground.dart';
import 'package:xournalpp/src/XppFile.dart';
import 'package:xournalpp/src/XppLayer.dart';
import 'package:xournalpp/src/XppPage.dart';
import 'package:xournalpp/src/globals.dart';
import 'package:xournalpp/widgets/EditingToolbar.dart';
import 'package:xournalpp/widgets/StorageProviderLabel.dart';
import 'package:xournalpp/widgets/ShapeTool.dart';
import 'package:xournalpp/widgets/LoadingFileDialog.dart';
import 'package:xournalpp/widgets/MainDrawer.dart';
import 'package:xournalpp/widgets/PointerListener.dart';
import 'package:xournalpp/widgets/StrokeRasterPolicy.dart';
import 'package:xournalpp/widgets/StrokeOpeningGate.dart';
import 'package:xournalpp/widgets/ToolBoxBottomSheet.dart';
import 'package:xournalpp/widgets/XppPageStack.dart';
import 'package:xournalpp/widgets/XppPagesBrowser.dart';

@visibleForTesting
String annotatedPdfFileName(String title) {
  final baseName = title.replaceFirst(
    RegExp(r'\.(?:xopp|pdf)$', caseSensitive: false),
    '',
  );
  return '${baseName}_annotated.pdf';
}

@visibleForTesting
List<({XppLayer layer, XppContent content, int index})>
duplicateSelectedContents(
  XppPage page,
  Set<XppContent> selectedContents, {
  Offset offset = const Offset(12, 12),
}) {
  final duplicates = <({XppLayer layer, XppContent content, int index})>[];

  for (final layer in page.layers ?? <XppLayer>[]) {
    final content = layer.content ?? <XppContent?>[];
    final updatedContent = <XppContent?>[];
    var duplicatedFromLayer = false;

    for (final item in content) {
      updatedContent.add(item);
      if (item == null || !selectedContents.contains(item)) continue;

      final duplicate = item.translatedBy(offset);
      final duplicateIndex = updatedContent.length;
      updatedContent.add(duplicate);
      duplicates.add((layer: layer, content: duplicate, index: duplicateIndex));
      duplicatedFromLayer = true;
    }

    if (duplicatedFromLayer) layer.content = updatedContent;
  }

  return duplicates;
}

@visibleForTesting
List<({XppLayer layer, XppContent content, int index})> pasteCopiedContents(
  XppPage page,
  List<({XppLayer layer, XppContent content})> copiedContents, {
  Offset offset = const Offset(12, 12),
}) {
  final pasted = <({XppLayer layer, XppContent content, int index})>[];

  for (final layer in page.layers ?? <XppLayer>[]) {
    final layerCopies = copiedContents.where(
      (copied) => identical(copied.layer, layer),
    );
    if (layerCopies.isEmpty) continue;

    final updatedContent = List<XppContent?>.from(
      layer.content ?? <XppContent?>[],
    );
    for (final copied in layerCopies) {
      final content = copied.content.translatedBy(offset);
      final index = updatedContent.length;
      updatedContent.add(content);
      pasted.add((layer: layer, content: content, index: index));
    }
    layer.content = updatedContent;
  }

  return pasted;
}

@visibleForTesting
Offset pasteOffsetForVisiblePage(
  Rect copiedBounds,
  Rect visiblePageBounds,
  Rect pageBounds,
) {
  final left = (visiblePageBounds.center.dx - copiedBounds.width / 2).clamp(
    pageBounds.left,
    max(pageBounds.left, pageBounds.right - copiedBounds.width),
  );
  final top = (visiblePageBounds.center.dy - copiedBounds.height / 2).clamp(
    pageBounds.top,
    max(pageBounds.top, pageBounds.bottom - copiedBounds.height),
  );
  return Offset(left - copiedBounds.left, top - copiedBounds.top);
}

@visibleForTesting
void resizePageForPdfIfEmpty(XppPage page, XppPageSize pdfSize) {
  final hasContent =
      page.layers?.any(
        (layer) => layer.content?.any((content) => content != null) ?? false,
      ) ??
      false;
  if (!hasContent) page.pageSize = pdfSize;
}

class CanvasPage extends StatefulWidget {
  CanvasPage({
    Key? key,
    this.file,
    this.filePath,
    this.initialPage = 0,
    this.pdfRenderService,
    this.recoveryDraftId,
    this.recoveryOriginalPath,
    this.checkpointOnOpen = false,
    this.slowSaveWarningDelay = const Duration(seconds: 30),
  }) : super(key: key);

  final XppFile? file;
  final String? filePath;
  final int initialPage;
  final PdfBackgroundRenderService? pdfRenderService;
  final String? recoveryDraftId;
  final String? recoveryOriginalPath;
  final bool checkpointOnOpen;

  /// How long an unfinished overwrite waits before showing a progress notice.
  /// Tests can shorten this without waiting 30 real seconds.
  final Duration slowSaveWarningDelay;

  @override
  _CanvasPageState createState() => _CanvasPageState();
}

class _CanvasPageState extends State<CanvasPage>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  static const String _exportPdfMenuItem = 'Export PDF...';
  static const String _sharePdfMenuItem = 'Share PDF...';
  static const int _defaultToolColor = 0xFF336699;
  static const int _defaultHighlighterColor = 0xFFFFFF00;
  static const Color _laserColor = Colors.redAccent;
  static const double _penMinWidth = 0.1;
  static const double _penMaxWidth = 3;
  static const int _penWidthDivisions = 29;
  static const double _highlighterMinWidth = 5;
  static const double _highlighterMaxWidth = 50;
  static const int _highlighterWidthDivisions = 45;
  static const double _eraserMinWidth = 1;
  static const double _eraserMaxWidth = 20;
  static const int _eraserWidthDivisions = 19;
  static const double _pageGap = 24;
  static const double _pageHorizontalPadding = 16;
  static const double _pageCardMargin = 4;
  static const Duration _zoomAnimationDuration = Duration(milliseconds: 180);
  static const Duration _backgroundRenderCommitDelay = Duration(
    milliseconds: 180,
  );
  static const Duration _viewportInteractionIdleDelay = Duration(
    milliseconds: 180,
  );

  XppFile? _file;
  String? filePath;

  int currentPage = 0;

  Color toolColor = Color(_defaultToolColor); // This is Colorfab3
  Color highlighterColor = Colors.yellow;
  double toolWidth = 2.6;
  double highlighterWidth = 20;
  double eraserWidth = 20;
  bool drawWithStylusOnly = false;
  bool simplifyStrokes = true;
  bool stylusPressureSensitivity = true;

  Map<PointerDeviceKind?, EditingTool> _toolData = {};
  ShapeSettings _shapeSettings = const ShapeSettings();
  PointerDeviceKind? _currentDevice = PointerDeviceKind.touch;
  final ValueNotifier<bool> _canPanViewportListenable = ValueNotifier(false);

  /// used fro parent-child communication
  final Map<int, GlobalKey<XppPageStackState>> _pageStackKeys = {};
  final Map<int, GlobalKey<PointerListenerState>> _pointerListenerKeys = {};
  final GlobalKey<EditingToolBarState> _editingToolbarKey = GlobalKey();
  final GlobalKey _pagesViewportKey = GlobalKey();
  late final StrokeRasterPolicy _strokeRasterPolicy;
  final ScrollController _pagesScrollController = ScrollController();
  final ScrollController _pagesHorizontalScrollController = ScrollController();
  late final AnimationController _zoomAnimationController;
  Timer? _backgroundRenderCommitTimer;
  Timer? _viewportInteractionIdleTimer;
  Animation<double>? _zoomAnimation;
  _TopScrollPosition? _zoomTopScrollPosition;
  final ValueNotifier<bool> _deferPdfRasterUpdates = ValueNotifier(false);
  final ValueNotifier<double> _viewportScale = ValueNotifier(1);

  double pageScale = 1;
  double _backgroundRenderScale = 1;
  double _strokeRasterScale = 1;
  double _lastViewportWidth = 0;

  bool savingFile = false;
  bool _transferring = false;
  bool _annotationMarginsEnabled = true;
  bool _pinchZoomActive = false;
  bool _viewportPinchZooming = false;
  int? _firstPanPointer;
  Offset? _firstPanOrigin;
  Offset? _firstPanLast;
  bool _firstPanAccepted = false;
  VelocityTracker? _firstPanVelocity;

  void _resetFirstPan() {
    _firstPanPointer = null;
    _firstPanOrigin = null;
    _firstPanLast = null;
    _firstPanAccepted = false;
    _firstPanVelocity = null;
  }

  bool _viewportPinchAccepted = false;
  final _viewportPinchIntent = PinchIntent();
  final Map<int, Offset> _viewportTouchPositions = {};
  late final _stylusPolicy = StylusInputPolicy()
    ..addListener(_refreshStylusPolicy);
  bool get _suppressPalmInput => _stylusPolicy.suppressTouch;

  bool _touchWasSuppressed = false;
  void _refreshStylusPolicy() {
    if (!mounted) return;
    final suppressed = _stylusPolicy.suppressTouch;
    _viewportTouchPositions.removeWhere(
      (pointer, _) => _stylusPolicy.rejects(pointer),
    );
    if (suppressed && _viewportPinchZooming) {
      _viewportPinchZooming = false;
      _viewportPinchAccepted = false;
      _lastViewportPinchDistance = null;
      _lastViewportPinchFocalPoint = null;
      if (_pinchZoomActive) _handlePinchZoomEnd();
    }
    if (suppressed) _resetFirstPan();
    if (suppressed && !_touchWasSuppressed) {
      for (final controller in [
        _pagesScrollController,
        _pagesHorizontalScrollController,
      ]) {
        if (controller.hasClients) controller.jumpTo(controller.offset);
      }
    }
    _touchWasSuppressed = suppressed;
    for (final key in _pointerListenerKeys.values) {
      key.currentState?.cancelRejectedPointers();
    }
    _setZoomableState();
    setState(() {});
  }

  double? _lastViewportPinchDistance;
  Offset? _lastViewportPinchFocalPoint;
  bool _allowPop = false;
  bool _confirmingLeave = false;
  bool _currentPageUpdateScheduled = false;
  bool _pdfBackgroundPrefetchScheduled = false;
  bool _pdfBackgroundPrefetchPendingUntilIdle = false;
  int _pdfBackgroundPrefetchGeneration = 0;
  final Object _prefetchOwner = Object();
  PdfBackgroundRenderService get _pdfService =>
      widget.pdfRenderService ?? pdfBackgroundRenderService;
  int _navigationGeneration = 0;
  int? _navigationTarget;
  _PinchAnchor? _pinchAnchor;
  Offset? _pinchFocalPoint;
  int _pinchGeneration = 0;
  bool _pinchCorrectionScheduled = false;
  int _revision = 0;
  int _savedRevision = 0;
  Future<void>? _pendingErase;
  bool _erasing = false;
  late final String _draftId;
  Timer? _draftTimer;
  final Set<int> _draftActivePointers = {};
  int _draftActivityGeneration = 0;
  Future<void> _draftWork = Future.value();
  int _draftRevision = -1;
  bool _hasRecoveryDraft = false;

  final Map<XppLayer, _EraserContentIndex> _eraserIndexes = {};
  final List<_UndoEntry> _undoStack = [];
  Set<XppContent> _selectedContents = {};
  List<({XppLayer layer, XppContent content})>? _copiedContents;
  PageGeometry? _pageGeometry;
  PageGeometry get _geometry => _pageGeometry ??= PageGeometry(_file!.pages!);
  List<_SelectionMoveOriginal>? _selectionMoveOriginals;
  final _selectionTranslation = ValueNotifier<Offset>(Offset.zero);
  final _selectionIndexes = <XppLayer, ContentSpatialIndex>{};

  @override
  void initState() {
    _setMetadata();
    super.initState();
    _strokeRasterPolicy =
        StrokeRasterPolicy(
            viewport: () {
              final box = _pagesViewportKey.currentContext?.findRenderObject();
              if (box is! RenderBox || !box.hasSize) return null;
              return box.localToGlobal(Offset.zero) & box.size;
            },
          )
          ..interactionActive = () =>
              _draftActivePointers.isNotEmpty ||
              _pinchZoomActive ||
              _viewportPinchZooming;
    if (_file?.cachedEdits == true) _revision = 1;
    _file?.onCacheError = () {
      if (mounted)
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(content: Text(S.of(context).cacheUpdateFailed)),
        );
    };
    if (_file != null &&
        _file!.storageNotebook == null &&
        filePath != null &&
        widget.recoveryDraftId == null) {
      final file = _file!;
      file.storage = localNotebookStorage;
      file.storageNotebook = StoredNotebook(
        backendId: 'local',
        id: filePath!,
        name: file.title ?? 'Untitled',
      );
    }
    _draftId = widget.recoveryDraftId ?? DraftRecovery.newId();
    if (widget.recoveryDraftId != null) {
      _revision = 1;
      _hasRecoveryDraft = true;
    }
    WidgetsBinding.instance.addObserver(this);
    _zoomAnimationController = AnimationController(
      vsync: this,
      duration: _zoomAnimationDuration,
    )..addListener(_handleZoomAnimationTick);
    _pagesScrollController.addListener(_scheduleCurrentPageFromScroll);
    loadToolSettings();
    unawaited(_rememberOpenedFile());
    _scheduleInputModeRefresh();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _scrollToPage(currentPage, animated: false);
      _schedulePdfBackgroundPrefetch();
      if (widget.checkpointOnOpen) _recordDraftActivity();
    });
  }

  Future<void> _rememberOpenedFile() async {
    final path = filePath;
    final file = _file;
    if (path == null || path.isEmpty || file == null) return;
    try {
      file.recentFolderPath ??= recentKnownFolderPath(
        file.storage,
        file.storageNotebook,
      );
      file.recentFileName ??= recentKnownFileName(
        file.storage,
        file.storageNotebook,
      );
      await RecentFiles.remember(
        path: path,
        name: file.title ?? Uri.tryParse(path)?.pathSegments.lastOrNull ?? path,
        preview: file.previewImage,
        currentPage: currentPage,
        backendId: file.storage?.id ?? file.storageNotebook?.backendId,
        knownModified: file.openedFromCache
            ? null
            : file.storageNotebook?.modified,
        pdfReferences: file.pages == null ? null : file.pdfReferences,
        readablePath: file.recentFolderPath,
        readableName: file.recentFileName,
        providerLabel: recentProviderLabel(file.storage),
      );
    } catch (error) {
      // History storage is optional; failure must not prevent editing.
      debugPrint('Could not remember opened document: $error');
    }
  }

  void _rememberCurrentPage() {
    final path = filePath;
    if (path == null || path.isEmpty) return;
    unawaited(
      RecentFiles.updatePage(
        path,
        currentPage,
        backendId: _file?.storage?.id,
      ).catchError((Object error) {
        debugPrint('Could not remember document position: $error');
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StrokeRasterScope(
      policy: _strokeRasterPolicy,
      child: StrokeOpeningGate(
        child: Focus(
          canRequestFocus: false,
          onKeyEvent: (_, _) {
            _recordDraftActivity();
            return KeyEventResult.ignored;
          },
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (event) {
              _draftActivePointers.add(event.pointer);
              _recordDraftActivity();
            },
            onPointerMove: (_) => _recordDraftActivity(),
            onPointerHover: (_) => _recordDraftActivity(),
            onPointerSignal: (_) => _recordDraftActivity(),
            onPointerUp: (event) {
              _draftActivePointers.remove(event.pointer);
              _recordDraftActivity();
            },
            onPointerCancel: (event) {
              _draftActivePointers.remove(event.pointer);
              _recordDraftActivity();
            },
            child: AbsorbPointer(
              absorbing: _erasing || _transferring,
              child: Stack(
                children: [
                  PdfSourceScope(
                    resolve: _resolvePdfSource,
                    child: LayoutBuilder(
                      builder: (context, constraints) => _buildEditor(
                        context,
                        embedToolbar: constraints.maxWidth >= 1000,
                        compactPhone: constraints.maxWidth < 600,
                        verticalPageBrowser:
                            constraints.maxWidth > constraints.maxHeight,
                      ),
                    ),
                  ),
                  if (_erasing || _transferring)
                    const Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: LinearProgressIndicator(),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<PdfBackgroundRenderSource> _resolvePdfSource(
    XppBackgroundPdf background,
  ) => _file!.resolvePdfSource(context, background, renderService: _pdfService);

  Widget _buildEditor(
    BuildContext context, {
    required bool embedToolbar,
    required bool compactPhone,
    required bool verticalPageBrowser,
  }) => MouseRegion(
    onExit: _stylusPolicy.exitProximity,
    child: Listener(
      onPointerHover: _stylusPolicy.hover,
      child: _buildEditorContent(
        context,
        embedToolbar: embedToolbar,
        compactPhone: compactPhone,
        verticalPageBrowser: verticalPageBrowser,
      ),
    ),
  );

  Widget _buildEditorContent(
    BuildContext context, {
    required bool embedToolbar,
    required bool compactPhone,
    required bool verticalPageBrowser,
  }) {
    final undoButton = IconButton(
      constraints: const BoxConstraints.tightFor(width: 48, height: 48),
      icon: const Icon(Icons.undo),
      onPressed: _canUndo ? _undoLastOperation : null,
      tooltip: S.of(context).undoLastOperation,
    );
    final compactToolbar = embedToolbar || compactPhone || !verticalPageBrowser;
    final tools = _buildEditingToolbar(compact: compactToolbar);
    final editingToolbar = compactPhone
        ? SizedBox(
            height: 48,
            child: Row(
              children: [
                undoButton,
                Expanded(child: tools),
              ],
            ),
          )
        : tools;
    final documentTitle = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Tooltip(
            message:
                '${_file?.title ?? S.of(context).newDocument}\n'
                '${compactPhone ? S.of(context).renameNotebook : S.of(context).doubleTapToChange}',
            child: GestureDetector(
              onTap: compactPhone ? _showTitleDialog : null,
              onDoubleTap: compactPhone ? null : _showTitleDialog,
              child: Text(
                _file?.title ?? S.of(context).newDocument,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
        if (_isDirty)
          Tooltip(
            message: S.of(context).cacheUnsaved,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Icon(Icons.circle, color: Colors.orange, size: 8),
            ),
          ),
        if (!compactPhone)
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 18),
            tooltip: S.of(context).renameNotebook,
            onPressed: _showTitleDialog,
          ),
      ],
    );
    return PopScope(
      canPop:
          !savingFile &&
          !_transferring &&
          !_erasing &&
          (_allowPop || !_isDirty),
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop || _confirmingLeave || _transferring) return;
        _confirmingLeave = true;
        if (!await _confirmLeave()) {
          _confirmingLeave = false;
          return;
        }
        if (!context.mounted) return;
        setState(() => _allowPop = true);
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          if (!context.mounted) return;
          final navigator = Navigator.of(context);
          if (navigator.canPop()) {
            navigator.pop(result);
          } else {
            await SystemNavigator.pop();
          }
        });
      },
      child: Scaffold(
        drawer: MainDrawer(onLeaveRequested: _confirmLeave),
        body: Column(
          children: [
            if (_file?.openedFromCache == true)
              MaterialBanner(
                content: Text(S.of(context).cacheWarning),
                leading: const Icon(Icons.offline_pin_outlined),
                actions: [
                  TextButton(
                    onPressed: savingFile ? null : () => saveFile(saveAs: true),
                    child: Text(S.of(context).cacheSaveCopy),
                  ),
                ],
              ),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Hero(
                      tag: 'ZoomArea',
                      child: _buildScrollablePages(),
                      /*ColorFiltered(
                  colorFilter: ColorFilter.mode(
                      Theme.of(context).colorScheme.surface.withOpacity(.5),
                      BlendMode.darken),
                  child: child,
                )*/
                    ),
                  ),
                  if (verticalPageBrowser)
                    Material(
                      color: Theme.of(context).colorScheme.surfaceContainer,
                      elevation: 4,
                      child: SafeArea(
                        left: false,
                        top: false,
                        child: SizedBox(
                          width: 88,
                          child: Center(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: _buildPageBrowser(
                                direction: Axis.vertical,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        appBar: AppBar(
          toolbarHeight: kToolbarHeight,
          titleSpacing: compactPhone ? 8 : null,
          title: embedToolbar
              ? Row(
                  children: [
                    Expanded(child: documentTitle),
                    const SizedBox(width: 16),
                    Expanded(flex: 3, child: editingToolbar),
                  ],
                )
              : documentTitle,
          actions: [
            if (!compactPhone) _buildZoomControls(context),
            if (!compactPhone) undoButton,
            savingFile
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation(
                          Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                  )
                : IconButton(
                    icon: Icon(Icons.save),
                    onPressed: saveFile,
                    tooltip: S.of(context).save,
                  ),
            PopupMenuButton<String>(
              onSelected: (item) async {
                if (item == S.of(context).zoomOut) _setScale(pageScale - 0.1);
                if (item == S.of(context).fitWidth) _fitPageToWidth();
                if (item == S.of(context).zoomIn) _setScale(pageScale + 0.1);
                if (item == S.of(context).annotationMarginsTitle) {
                  await _createAnnotationMarginCopy();
                  return;
                }
                if (item == S.of(context).saveAs) saveFile(saveAs: true);
                if (item == S.of(context).moveTo) _moveNotebook();
                if (item == S.of(context).sharePage) shareScreenshot();
                if (item == _exportPdfMenuItem) exportPdf();
                if (item == _sharePdfMenuItem) sharePdf();
              },
              itemBuilder: (BuildContext context) {
                final items =
                    {
                      S.of(context).saveAs,
                      if (_annotationMarginsEnabled)
                        S.of(context).annotationMarginsTitle,
                      S.of(context).moveTo,
                      if (!kIsWeb) S.of(context).sharePage,
                      if (!kIsWeb) _exportPdfMenuItem,
                      if (_sharePdfSupported) _sharePdfMenuItem,
                    }.map((String choice) {
                      return PopupMenuItem<String>(
                        value: choice,
                        enabled: choice == S.of(context).annotationMarginsTitle
                            ? _canCreateAnnotationMarginCopy
                            : choice != S.of(context).moveTo ||
                                  (!savingFile &&
                                      !_transferring &&
                                      _draftActivePointers.isEmpty &&
                                      _file?.openedFromCache == false &&
                                      canTransferNotebook(
                                        _file?.storage,
                                        _file?.storageNotebook,
                                      )),
                        child:
                            choice == S.of(context).moveTo &&
                                _file?.openedFromCache == true
                            ? Tooltip(
                                message: S.of(context).moveNeedsFreshSource,
                                child: Text(choice),
                              )
                            : Text(choice),
                      );
                    }).toList();
                return [
                  ...items,
                  if (compactPhone) ...[
                    const PopupMenuDivider(),
                    PopupMenuItem<String>(
                      enabled: false,
                      child: Text(
                        '${S.of(context).zoomControls} (${(pageScale * 100).round()}%)',
                      ),
                    ),
                    for (final label in [
                      S.of(context).zoomOut,
                      S.of(context).fitWidth,
                      S.of(context).zoomIn,
                    ])
                      PopupMenuItem<String>(value: label, child: Text(label)),
                  ],
                ];
              },
            ),
          ],
          bottom: embedToolbar
              ? null
              : PreferredSize(
                  preferredSize: Size.fromHeight(compactToolbar ? 48 : 64),
                  child: editingToolbar,
                ),
        ),
        bottomNavigationBar: verticalPageBrowser
            ? null
            : BottomAppBar(
                height: compactPhone ? 48 : null,
                padding: compactPhone ? EdgeInsets.zero : null,
                shape: kIsWeb ? null : CircularNotchedRectangle(),
                child: Container(
                  color: Theme.of(context).colorScheme.surfaceContainer,
                  constraints: BoxConstraints(maxHeight: 72),
                  child: Center(
                    child: _buildPageBrowser(compact: compactPhone),
                  ),
                ),
              ),
      ),
    );
  }

  XppPagesBrowser _buildPageBrowser({
    Axis direction = Axis.horizontal,
    bool compact = false,
  }) {
    return XppPagesBrowser(
      compact: compact,
      direction: direction,
      currentPage: currentPage,
      pageCount: _file!.pages!.length,
      onPageChange: _switchToPage,
      onPageAdd: _addPageAfterCurrent,
      onPageDelete: () => _deletePage(currentPage),
    );
  }

  EditingToolBar _buildEditingToolbar({required bool compact}) {
    return EditingToolBar(
      compact: compact,
      key: _editingToolbarKey,
      deviceMap: _toolData,
      shapeSettings: _shapeSettings,
      onShapeSettingsChanged: (settings) =>
          setState(() => _shapeSettings = settings),
      getColor: getColor,
      getWidth: getWidth,
      getMinWidth: getMinWidth,
      getMaxWidth: getMaxWidth,
      getWidthDivisions: getWidthDivisions,
      onBackgroundSettings: _showBackgroundSettings,
      onPasteSelection: _canPasteSelection(_file!.pages![currentPage])
          ? _pasteSelection
          : null,
      onWidthChange: (newWidth, tool) {
        setState(() {
          if (tool == EditingTool.ERASER) {
            eraserWidth = newWidth * 2;
          } else if (tool == EditingTool.HIGHLIGHT) {
            highlighterWidth = newWidth;
          } else {
            toolWidth =
                newWidth * 2; // average pressure is 0.5, so multiplying by 2
          }
        });
        rememberToolSettings();
      },
      onColorChange: (newColor, tool) {
        setState(() {
          if (tool == EditingTool.HIGHLIGHT) {
            highlighterColor = newColor;
          } else {
            toolColor = newColor;
          }
        });
        rememberToolSettings();
      },
      onNewDeviceMap: (newDeviceMap) => setState(() {
        _toolData = newDeviceMap!;
        _setZoomableState();
        if (_activeTool != EditingTool.SELECT) {
          _cancelSelectionMove();
          _selectedContents = {};
        }
      }),
    );
  }

  void _setMetadata() {
    _file = widget.file;
    _pageGeometry = null;
    filePath = widget.filePath ?? widget.file?.storageNotebook?.id;
    currentPage =
        (_file?.openedFromCache == true
                ? _file!.cachedPage
                : widget.initialPage)
            .clamp(0, max((_file?.pages?.length ?? 1) - 1, 0))
            .toInt();
  }

  GlobalKey<XppPageStackState> get _currentPageStackKey =>
      _pageStackKeyFor(currentPage);

  void _preservePositionOnResize(double newWidth) {
    if (_lastViewportWidth <= 0 ||
        newWidth == _lastViewportWidth ||
        !_pagesScrollController.hasClients ||
        _navigationTarget != null ||
        _pinchZoomActive)
      return;
    final pages = _file?.pages;
    if (pages == null || pages.isEmpty) return;
    // Capture document coordinates before replacing the previous viewport width.
    final oldWidth = _pageDisplayWidth(_lastViewportWidth);
    final y = _pagesScrollController.offset;
    final index = _geometry.pageAt(
      y,
      oldWidth,
      _pageGap + _pageCardMargin * 2,
      _pageGap + _pageCardMargin,
    );
    final page = pages[index];
    final fraction =
        (y - _pageScrollOffset(index)) /
        _pageDisplayHeightForScale(index, pageScale);
    final horizontalFraction = _pagesHorizontalScrollController.hasClients
        ? (_pagesHorizontalScrollController.offset -
                  _pageLeftForScale(pageScale)) /
              oldWidth
        : 0.0;
    final generation = _pinchGeneration;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          generation != _pinchGeneration ||
          _lastViewportWidth != newWidth ||
          !_pagesScrollController.hasClients)
        return;
      final index = _geometry.indexOf(page);
      if (index < 0) return;
      void restore(ScrollController controller, double target) {
        if (!controller.hasClients) return;
        final position = controller.position;
        final offset = target
            .clamp(position.minScrollExtent, position.maxScrollExtent)
            .toDouble();
        if (position.pixels != offset) controller.jumpTo(offset);
      }

      restore(
        _pagesScrollController,
        _pageScrollOffset(index) +
            fraction * _pageDisplayHeightForScale(index, pageScale),
      );
      restore(
        _pagesHorizontalScrollController,
        _pageLeftForScale(pageScale) +
            horizontalFraction * _pageDisplayWidth(newWidth),
      );
      _updateCurrentPageFromScroll();
      _strokeRasterPolicy.viewportChanged();
    });
  }

  Widget _buildScrollablePages() {
    final pages = _file?.pages ?? <XppPage>[];
    return ValueListenableBuilder<double>(
      valueListenable: _viewportScale,
      builder: (context, viewportScale, _) => LayoutBuilder(
        builder: (context, constraints) {
          _preservePositionOnResize(constraints.maxWidth);
          _lastViewportWidth = constraints.maxWidth;
          final contentWidth = max(
            constraints.maxWidth,
            _pageDisplayWidthForScale(constraints.maxWidth, viewportScale) +
                (_pageHorizontalPadding + _pageCardMargin) * 2,
          );
          return Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: _handleViewportPointerDown,
            onPointerMove: _handleViewportPointerMove,
            onPointerUp: _handleViewportPointerUp,
            onPointerCancel: _handleViewportPointerUp,
            onPointerSignal: _handleViewportPointerSignal,
            child: SingleChildScrollView(
              key: _pagesViewportKey,
              controller: _pagesHorizontalScrollController,
              physics: _viewportScrollPhysics,
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: contentWidth,
                height: constraints.maxHeight,
                child: NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification is ScrollStartNotification ||
                        notification is ScrollUpdateNotification ||
                        notification is UserScrollNotification) {
                      _noteViewportInteraction();
                    }
                    _scheduleCurrentPageFromScroll();
                    return false;
                  },
                  child: ListView.builder(
                    controller: _pagesScrollController,
                    physics: _viewportScrollPhysics,
                    padding: const EdgeInsets.symmetric(vertical: _pageGap),
                    itemExtentBuilder: (index, _) => _pageItemExtentForScale(
                      index,
                      _lastViewportWidth,
                      viewportScale,
                    ),
                    scrollCacheExtent: ScrollCacheExtent.pixels(
                      _scrollCacheExtent(_lastViewportWidth, viewportScale),
                    ),
                    itemCount: pages.length,
                    itemBuilder: (context, index) => _buildScrollablePage(
                      context,
                      index,
                      _lastViewportWidth,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _handleViewportPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (_) {
      _panPages(-event.scrollDelta);
    });
  }

  void _handleViewportPointerDown(PointerDownEvent event) {
    if (!event.position.dx.isFinite || !event.position.dy.isFinite) return;
    if (event.kind == PointerDeviceKind.stylus ||
        event.kind == PointerDeviceKind.invertedStylus) {
      _stylusPolicy.down(event);
      _viewportTouchPositions.clear();
      if (_viewportPinchZooming) {
        _viewportPinchZooming = false;
        _lastViewportPinchDistance = null;
        _lastViewportPinchFocalPoint = null;
        if (_viewportPinchAccepted) _handlePinchZoomEnd();
        _viewportPinchAccepted = false;
      }
      for (final controller in [
        _pagesScrollController,
        _pagesHorizontalScrollController,
      ]) {
        if (controller.hasClients) controller.jumpTo(controller.offset);
      }
      _setZoomableState();
      setState(() {});
      return;
    }
    _stylusPolicy.down(event);
    if (_stylusPolicy.rejects(event.pointer)) return;
    _cancelPageNavigation();
    if (!_viewportPinchZooming) _supersedeViewportCorrection();
    if (event.kind != PointerDeviceKind.touch) return;
    _noteViewportInteraction();

    _viewportTouchPositions[event.pointer] = event.position;
    if (_viewportTouchPositions.length == 1 &&
        _canPanViewport &&
        _pagesScrollController.hasClients &&
        !_pagesScrollController.position.physics.allowUserScrolling) {
      // The previous input mode had removed Scrollable's drag recognizer.
      // It cannot join a contact that already began, so handle that contact
      // until release. Subsequent contacts use the normal recognizer.
      _firstPanPointer = event.pointer;
      _firstPanOrigin = event.position;
      _firstPanLast = event.position;
      _firstPanVelocity = VelocityTracker.withKind(PointerDeviceKind.touch)
        ..addPosition(event.timeStamp, event.position);
    }
    if (_viewportTouchPositions.length > 1) _resetFirstPan();
    if (_viewportPinchZooming) {
      if (!_viewportPinchAccepted) return;
      for (final key in _pointerListenerKeys.values) {
        key.currentState?.cancelForViewportGesture();
      }
      return;
    }
    if (_viewportTouchPositions.length != 2) {
      return;
    }

    final metrics = _currentViewportPinchMetrics();
    if (metrics == null) return;

    _viewportPinchZooming = true;
    _lastViewportPinchDistance = metrics.distance;
    _lastViewportPinchFocalPoint = metrics.focalPoint;
    _viewportPinchAccepted = false;
    _viewportPinchIntent.begin(metrics.distance, metrics.focalPoint);
    setState(() {});
  }

  void _handleViewportPointerMove(PointerMoveEvent event) {
    if (!event.position.dx.isFinite || !event.position.dy.isFinite) return;
    if (_stylusPolicy.rejects(event.pointer) || _stylusPolicy.stylusActive)
      return;
    if (event.kind == PointerDeviceKind.touch &&
        _viewportTouchPositions.containsKey(event.pointer)) {
      _viewportTouchPositions[event.pointer] = event.position;
      _noteViewportInteraction();
    }
    if (_firstPanPointer == event.pointer &&
        _viewportTouchPositions.length == 1 &&
        _canPanViewport) {
      _firstPanVelocity?.addPosition(event.timeStamp, event.position);
      final distance = event.position - _firstPanOrigin!;
      if (!_firstPanAccepted && distance.distance > kTouchSlop) {
        _firstPanAccepted = true;
        _panPages(distance - distance / distance.distance * kTouchSlop);
      } else if (_firstPanAccepted) {
        _panPages(event.position - _firstPanLast!);
      }
      _firstPanLast = event.position;
      return;
    }
    if (!_viewportPinchZooming) return;

    final metrics = _currentViewportPinchMetrics();
    final previousDistance = _lastViewportPinchDistance;
    final previousFocalPoint = _lastViewportPinchFocalPoint;
    if (metrics == null ||
        previousDistance == null ||
        previousDistance <= 0 ||
        previousFocalPoint == null) {
      return;
    }

    if (!_viewportPinchAccepted) {
      if (!_viewportPinchIntent.accepts(metrics.distance, metrics.focalPoint))
        return;
      _viewportPinchAccepted = true;
      for (final key in _pointerListenerKeys.values) {
        key.currentState?.cancelForViewportGesture();
      }
      _handlePinchZoomStart(previousFocalPoint);
    }
    _lastViewportPinchDistance = metrics.distance;
    _lastViewportPinchFocalPoint = metrics.focalPoint;
    if (metrics.distance < PinchIntent.minimumSeparation ||
        previousDistance < PinchIntent.minimumSeparation)
      return;
    _handlePinchZoomUpdate(
      scaleDelta: metrics.distance / previousDistance,
      globalFocalPoint: metrics.focalPoint,
      globalFocalDelta: metrics.focalPoint - previousFocalPoint,
    );
  }

  void _handleViewportPointerUp(PointerEvent event) {
    if (_firstPanPointer == event.pointer) {
      final velocity = event is PointerUpEvent && _firstPanAccepted
          ? _firstPanVelocity?.getVelocity().pixelsPerSecond
          : null;
      _resetFirstPan();
      if (velocity != null && !_stylusPolicy.rejects(event.pointer)) {
        void fling(ScrollController controller, double speed) {
          if (!controller.hasClients || speed.abs() < kMinFlingVelocity) return;
          final position = controller.position;
          if (position is ScrollPositionWithSingleContext) {
            position.goBallistic(
              (-speed).clamp(-kMaxFlingVelocity, kMaxFlingVelocity).toDouble(),
            );
          }
        }

        fling(_pagesScrollController, velocity.dy);
        fling(_pagesHorizontalScrollController, velocity.dx);
      }
    }
    final rejected = _stylusPolicy.rejects(event.pointer);
    _stylusPolicy.up(event);
    if (rejected ||
        event.kind == PointerDeviceKind.stylus ||
        event.kind == PointerDeviceKind.invertedStylus)
      return;
    if (event.kind == PointerDeviceKind.touch) {
      _viewportTouchPositions.remove(event.pointer);
    }

    if (!_viewportPinchZooming) return;
    if (_viewportTouchPositions.length >= 2) {
      final metrics = _currentViewportPinchMetrics();
      if (metrics != null)
        _viewportPinchIntent.begin(metrics.distance, metrics.focalPoint);
      _lastViewportPinchDistance = metrics?.distance;
      _lastViewportPinchFocalPoint = metrics?.focalPoint;
      if (metrics != null) {
        _applyPinchAnchor();
        _capturePinchAnchor(metrics.focalPoint);
      }
      return;
    }

    _viewportPinchZooming = false;
    _lastViewportPinchDistance = null;
    _lastViewportPinchFocalPoint = null;
    if (_viewportPinchAccepted) _handlePinchZoomEnd();
    _viewportPinchAccepted = false;
    setState(() {});
  }

  _ViewportPinchMetrics? _currentViewportPinchMetrics() {
    if (_viewportTouchPositions.length < 2) return null;
    final points = _viewportTouchPositions.values.take(2).toList();
    final focalPoint = Offset(
      (points[0].dx + points[1].dx) / 2,
      (points[0].dy + points[1].dy) / 2,
    );
    return _ViewportPinchMetrics(
      focalPoint: focalPoint,
      distance: (points[1] - points[0]).distance,
    );
  }

  Widget _buildScrollablePage(
    BuildContext context,
    int pageIndex,
    double viewportWidth,
  ) {
    final page = _file!.pages![pageIndex];
    final displayWidth = _pageDisplayWidthForScale(viewportWidth, pageScale);
    final displayHeight = displayWidth / page.pageSize!.ratio;
    final backgroundDisplayWidth = _pageDisplayWidthForScale(
      viewportWidth,
      _backgroundRenderScale,
    );
    final backgroundDisplayHeight =
        backgroundDisplayWidth / page.pageSize!.ratio;
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    final isActivePage = pageIndex == currentPage;

    return Padding(
      padding: const EdgeInsets.only(
        left: _pageHorizontalPadding,
        right: _pageHorizontalPadding,
        bottom: _pageGap,
      ),
      child: Center(
        child: Card(
          margin: const EdgeInsets.all(_pageCardMargin),
          elevation: isActivePage ? 12 : 6,
          color: Colors.white,
          child: SizedBox(
            width: displayWidth,
            height: displayHeight,
            child: FittedBox(
              child: PointerListener(
                key: _pointerListenerKeyFor(pageIndex),
                viewportGesturesExternallyManaged: true,
                toolData: _toolData,
                shapeSettings: _shapeSettings,
                onNewShape: (contents) =>
                    _addContentsToPage(pageIndex, contents),
                strokeWidth: toolWidth,
                highlighterWidth: highlighterWidth,
                eraserWidth: eraserWidth,
                color: toolColor,
                highlighterColor: highlighterColor,
                laserColor: _laserColor,
                drawWithStylusOnly: drawWithStylusOnly,
                simplifyStrokes: simplifyStrokes,
                stylusPressureSensitivity: stylusPressureSensitivity,
                canPanViewportListenable: _canPanViewportListenable,
                stylusPolicy: _stylusPolicy,
                onPointerActivity: () => _activatePageForEditing(pageIndex),
                onPan: _panPages,
                onDeviceChange: _handleDeviceChange,
                filterEraser: ({Offset? coordinates, double? radius}) {
                  _activatePageForEditing(pageIndex);
                  _eraseContentAt(coordinates: coordinates, radius: radius);
                },
                filterEraserPath:
                    ({List<Offset>? coordinates, double? radius}) {
                      _activatePageForEditing(pageIndex);
                      _eraseContentAlongPath(
                        coordinates: coordinates,
                        radius: radius,
                      );
                    },
                onSelectionRegionChange: (region) {
                  _activatePageForEditing(pageIndex);
                  _selectRegion(region);
                },
                onSelectionClear: () {
                  _activatePageForEditing(pageIndex);
                  _clearSelection();
                },
                shouldMoveSelection: (position) {
                  _activatePageForEditing(pageIndex);
                  return _shouldMoveSelection(position);
                },
                onSelectionMoveCancel: _cancelSelectionMove,
                onSelectionMove: (delta, {bool done = false}) {
                  _activatePageForEditing(pageIndex);
                  _moveSelection(delta, done: done);
                },
                onSwipeLeft: () => _switchToPage(pageIndex + 1),
                onSwipeRight: () => _switchToPage(pageIndex - 1),
                onNewContent: (newContent) =>
                    _addContentToPage(pageIndex, newContent),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Stack(
                    children: [
                      XppPageStack(
                        key: _pageStackKeyFor(pageIndex),
                        page: page,
                        rasterScale:
                            _pageDisplayWidthForScale(
                              viewportWidth,
                              _strokeRasterScale,
                            ) /
                            page.pageSize!.width!,
                        keepAlive: false,
                        backgroundTargetPixelWidth:
                            backgroundDisplayWidth * devicePixelRatio,
                        backgroundTargetPixelHeight:
                            backgroundDisplayHeight * devicePixelRatio,
                        deferBackgroundRasterUpdates: _deferPdfRasterUpdates,
                        activeTool: isActivePage ? _activeTool : null,
                        selectionTranslation: isActivePage
                            ? _selectionTranslation
                            : null,
                        selectedContents: isActivePage
                            ? _selectedContents
                            : const <XppContent>{},
                        onSelectContent: (layer, content) {
                          _activatePageForEditing(pageIndex);
                          _selectContent(layer, content);
                        },
                        onDeleteSelection: () {
                          _activatePageForEditing(pageIndex);
                          _deleteSelection();
                        },
                        onDuplicateSelection: () {
                          _activatePageForEditing(pageIndex);
                          _duplicateSelection();
                        },
                        onReplaceContent: (layer, oldContent, newContent) {
                          _activatePageForEditing(pageIndex);
                          _replaceContent(layer, oldContent, newContent);
                        },
                        onContentPointerDown: (event) =>
                            _pointerListenerKeyFor(pageIndex).currentState
                                ?.markContentPointerDown(event),
                      ),
                      if (kDebugMode) _buildPageTopCoordinateOverlay(pageIndex),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  GlobalKey<XppPageStackState> _pageStackKeyFor(int pageIndex) {
    return _pageStackKeys.putIfAbsent(
      pageIndex,
      () => GlobalKey<XppPageStackState>(),
    );
  }

  GlobalKey<PointerListenerState> _pointerListenerKeyFor(int pageIndex) {
    return _pointerListenerKeys.putIfAbsent(
      pageIndex,
      () => GlobalKey<PointerListenerState>(),
    );
  }

  Widget _buildPageTopCoordinateOverlay(int pageIndex) {
    return Positioned(
      left: 8,
      top: 8,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: .72),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: DefaultTextStyle(
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                height: 1.2,
              ),
              child: AnimatedBuilder(
                animation: _pagesScrollController,
                builder: (context, _) {
                  final topOffset = _pageScrollOffset(pageIndex);
                  final currentOffset = _pagesScrollController.hasClients
                      ? _pagesScrollController.offset
                      : 0.0;
                  final topCoordinate = _pageCoordinateForScrollOffset(
                    pageIndex,
                    topOffset,
                  );
                  final currentCoordinate = _pageCoordinateForScrollOffset(
                    pageIndex,
                    currentOffset,
                  );

                  return Text(
                    'p${pageIndex + 1} top ${topOffset.toStringAsFixed(1)} '
                    '-> ${_formatCoordinate(topCoordinate)}\n'
                    'current ${currentOffset.toStringAsFixed(1)} '
                    '-> ${_formatCoordinate(currentCoordinate)}',
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatCoordinate(Offset? coordinate) {
    if (coordinate == null) return 'unavailable';
    return '(${coordinate.dx.toStringAsFixed(1)}, '
        '${coordinate.dy.toStringAsFixed(1)})';
  }

  Offset? _pageCoordinateForScrollOffset(int pageIndex, double scrollOffset) {
    final pages = _file?.pages ?? <XppPage>[];
    if (pageIndex < 0 || pageIndex >= pages.length) return null;

    final page = pages[pageIndex];
    final pageSize = page.pageSize?.toSize();
    if (pageSize == null) return null;

    final displayWidth = _pageDisplayWidth(_lastViewportWidth);
    final displayHeight = displayWidth / page.pageSize!.ratio;
    final pageTopOffset = _pageScrollOffset(pageIndex);
    final y =
        ((scrollOffset - pageTopOffset) / displayHeight) * pageSize.height;

    return Offset(0, y);
  }

  void _clearPageWidgetKeys() {
    _cancelSelectionMove();
    _selectionIndexes.clear();
    _pageGeometry = null;
    _cancelPageNavigation();
    _invalidatePrefetch();
    _pinchGeneration++;
    _pinchCorrectionScheduled = false;
    _pinchAnchor = null;
    _pageStackKeys.clear();
    _pointerListenerKeys.clear();
  }

  void _activatePageForEditing(int pageIndex) {
    _cancelPageNavigation();
    _setCurrentPage(pageIndex);
  }

  void _setCurrentPage(int pageIndex) {
    final pages = _file?.pages;
    if (pages == null || pages.isEmpty) return;
    if (pageIndex < 0 || pageIndex >= pages.length) return;
    if (pageIndex == currentPage) return;
    _cancelSelectionMove();

    _invalidatePrefetch();

    setState(() {
      currentPage = pageIndex;
      _selectedContents = {};
      _invalidateEraserIndex();
    });
    _rememberCurrentPage();
    _schedulePdfBackgroundPrefetch();
  }

  void _schedulePdfBackgroundPrefetch() {
    if (_deferPdfRasterUpdates.value || _pinchZoomActive) {
      _pdfBackgroundPrefetchPendingUntilIdle = true;
      return;
    }
    if (_pdfBackgroundPrefetchScheduled) return;
    _pdfBackgroundPrefetchScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pdfBackgroundPrefetchScheduled = false;
      if (!mounted) return;
      if (_deferPdfRasterUpdates.value || _pinchZoomActive) {
        _pdfBackgroundPrefetchPendingUntilIdle = true;
        return;
      }
      _prefetchPdfBackgroundWindow();
    });
    // Idle timers do not otherwise guarantee that another frame will occur.
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _noteViewportInteraction() {
    _strokeRasterPolicy.noteActivity();
    if (!_deferPdfRasterUpdates.value) {
      _invalidatePrefetch();
      _pdfBackgroundPrefetchPendingUntilIdle = true;
      _deferPdfRasterUpdates.value = true;
    }
    _viewportInteractionIdleTimer?.cancel();
    _viewportInteractionIdleTimer = Timer(_viewportInteractionIdleDelay, () {
      if (!mounted) return;
      if (_pinchZoomActive || _viewportPinchZooming) {
        _noteViewportInteraction();
        return;
      }
      _deferPdfRasterUpdates.value = false;
      if (_pdfBackgroundPrefetchPendingUntilIdle) {
        _pdfBackgroundPrefetchPendingUntilIdle = false;
        _schedulePdfBackgroundPrefetch();
      }
    });
  }

  void _prefetchPdfBackgroundWindow() {
    final pages = _file?.pages;
    if (pages == null || pages.isEmpty) return;

    _invalidatePrefetch();
    final generation = _pdfBackgroundPrefetchGeneration;
    final prefetchPages = <int>{
      for (var i = currentPage - 1; i <= currentPage + 1; i++)
        if (i >= 0 && i < pages.length) i,
    };

    for (final pageIndex in [currentPage, currentPage - 1, currentPage + 1]) {
      if (!prefetchPages.contains(pageIndex)) continue;
      unawaited(
        _prefetchPdfBackgroundPage(
          pageIndex,
          PdfBackgroundRenderVariant.full,
          generation,
        ),
      );
    }
  }

  void _invalidatePrefetch() {
    _pdfBackgroundPrefetchGeneration++;
    _pdfService.cancelRequests(_prefetchOwner);
  }

  Future<void> _prefetchPdfBackgroundPage(
    int pageIndex,
    PdfBackgroundRenderVariant variant,
    int generation,
  ) async {
    final pages = _file?.pages;
    if (pages == null || pageIndex < 0 || pageIndex >= pages.length) return;

    final page = pages[pageIndex];
    final background = page.background;
    if (background is! XppBackgroundPdf) return;
    final filename = background.filename;
    if (filename == null || filename.isEmpty) return;

    try {
      // Warm only resolved document snapshots; prefetch must never open UI.
      final pendingSource = _file!.resolvedPdfSource(background, _pdfService);
      if (pendingSource == null) return;
      final source = await pendingSource;
      if (!mounted || generation != _pdfBackgroundPrefetchGeneration) return;
      if (!identical(pages[pageIndex], page) ||
          !identical(page.background, background))
        return;
      final pageSize = page.pageSize!.toSize();
      final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
      final width = _pageDisplayWidthForScale(
        _lastViewportWidth,
        _backgroundRenderScale,
      );
      await _pdfService.request(
        source,
        background.page,
        variant,
        targetWidth: width * devicePixelRatio,
        targetHeight: width / page.pageSize!.ratio * devicePixelRatio,
        pageWidthPoints: pageSize.width,
        pageHeightPoints: pageSize.height,
        priority: PdfBackgroundRenderPriority.prefetch,
        owner: _prefetchOwner,
      );
    } catch (_) {
      // Prefetch should never interrupt scrolling with missing-file UI.
    }
  }

  void _scheduleCurrentPageFromScroll() {
    if (_currentPageUpdateScheduled) return;
    _currentPageUpdateScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _currentPageUpdateScheduled = false;
      if (mounted) {
        _updateCurrentPageFromScroll();
        _strokeRasterPolicy.viewportChanged();
      }
    });
  }

  void _updateCurrentPageFromScroll() {
    if (_navigationTarget != null) return;
    if (!_pagesScrollController.hasClients || _lastViewportWidth <= 0) return;
    final position = _pagesScrollController.position;
    final viewportCenter = position.pixels + position.viewportDimension / 2;
    final pages = _file?.pages;
    if (pages == null || pages.isEmpty) return;

    final displayWidth = _pageDisplayWidthForScale(
      _lastViewportWidth,
      pageScale,
    );
    final candidate = _geometry.pageAt(
      viewportCenter,
      displayWidth,
      _pageGap + _pageCardMargin * 2,
      _pageGap + _pageCardMargin,
    );
    var bestPage = candidate;
    final bestDistance = _pageCenterDistance(
      candidate,
      viewportCenter,
      displayWidth,
    );
    if (candidate + 1 < pages.length &&
        _pageCenterDistance(candidate + 1, viewportCenter, displayWidth) <
            bestDistance) {
      bestPage = candidate + 1;
    }

    if (bestPage != currentPage) _setCurrentPage(bestPage);
  }

  double _pageCenterDistance(int pageIndex, double y, double displayWidth) {
    final page = _file!.pages![pageIndex];
    final top = _geometry.offset(
      pageIndex,
      displayWidth,
      _pageGap + _pageCardMargin * 2,
      _pageGap + _pageCardMargin,
    );
    final height = displayWidth / page.pageSize!.ratio;
    return (top + height / 2 - y).abs();
  }

  void _scrollToPage(int pageIndex, {bool animated = true}) {
    if (!_pagesScrollController.hasClients) return;
    _supersedeViewportCorrection();

    final generation = ++_navigationGeneration;
    _navigationTarget = pageIndex;

    final offset = _pageScrollOffset(pageIndex);
    final maxOffset = _pagesScrollController.position.maxScrollExtent;
    final target = offset.clamp(0.0, maxOffset).toDouble();
    if (animated) {
      unawaited(
        _pagesScrollController
            .animateTo(
              target,
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
            )
            .then((_) {
              if (!mounted || generation != _navigationGeneration) return;
              _navigationTarget = null;
              _scheduleCurrentPageFromScroll();
            }),
      );
    } else {
      _pagesScrollController.jumpTo(target);
      _navigationTarget = null;
    }
  }

  void _cancelPageNavigation() {
    if (_navigationTarget == null) return;
    _navigationGeneration++;
    _navigationTarget = null;
    if (_pagesScrollController.hasClients) {
      _pagesScrollController.jumpTo(_pagesScrollController.offset);
    }
  }

  void _panPages(Offset delta, {bool duringPinch = false}) {
    if (_pinchZoomActive && !duringPinch) return;
    if (!duringPinch) _supersedeViewportCorrection();
    _cancelPageNavigation();
    _noteViewportInteraction();

    if (_pagesHorizontalScrollController.hasClients) {
      final horizontal = _pagesHorizontalScrollController.position;
      final target = (horizontal.pixels - delta.dx)
          .clamp(horizontal.minScrollExtent, horizontal.maxScrollExtent)
          .toDouble();
      if (target != horizontal.pixels) {
        _pagesHorizontalScrollController.jumpTo(target);
      }
    }

    if (_pagesScrollController.hasClients) {
      final vertical = _pagesScrollController.position;
      final target = (vertical.pixels - delta.dy)
          .clamp(vertical.minScrollExtent, vertical.maxScrollExtent)
          .toDouble();
      if (target != vertical.pixels) {
        _pagesScrollController.jumpTo(target);
      }
    }
  }

  void _clampHorizontalScroll() {
    if (!_pagesHorizontalScrollController.hasClients) return;
    final horizontal = _pagesHorizontalScrollController.position;
    final target = horizontal.pixels
        .clamp(horizontal.minScrollExtent, horizontal.maxScrollExtent)
        .toDouble();
    if (target != horizontal.pixels) {
      _pagesHorizontalScrollController.jumpTo(target);
    }
  }

  double _pageScrollOffset(int pageIndex) {
    return _pageScrollOffsetForScale(pageIndex, pageScale);
  }

  double _pageScrollOffsetForScale(int pageIndex, double scale) {
    return _geometry.offset(
      pageIndex,
      _pageDisplayWidthForScale(_lastViewportWidth, scale),
      _pageGap + _pageCardMargin * 2,
      _pageGap + _pageCardMargin,
    );
  }

  double _scrollCacheExtent(double viewportWidth, double scale) {
    final pages = _file?.pages;
    if (pages == null || pages.isEmpty) return 1200;
    final displayWidth = _pageDisplayWidthForScale(viewportWidth, scale);
    final currentIndex = currentPage.clamp(0, pages.length - 1);
    final averageHeight =
        pages
            .skip(max(0, currentIndex - 1))
            .take(3)
            .map((page) => displayWidth / page.pageSize!.ratio)
            .fold<double>(0, (total, height) => total + height) /
        min(3, pages.length);
    return (averageHeight + _pageGap + _pageCardMargin * 2) * 1.5;
  }

  double? _pageItemExtentForScale(
    int pageIndex,
    double viewportWidth,
    double scale,
  ) {
    final pages = _file?.pages ?? <XppPage>[];
    if (pageIndex < 0 || pageIndex >= pages.length) return null;

    final displayWidth = _pageDisplayWidthForScale(viewportWidth, scale);
    return displayWidth / pages[pageIndex].pageSize!.ratio +
        _pageGap +
        _pageCardMargin * 2;
  }

  _TopScrollPosition? _currentTopScrollPosition() {
    if (!_pagesScrollController.hasClients) return null;

    final pages = _file?.pages ?? <XppPage>[];
    if (pages.isEmpty) return null;

    final scrollOffset = _pagesScrollController.offset;
    final pageIndex = _geometry.pageAt(
      scrollOffset,
      _pageDisplayWidthForScale(_lastViewportWidth, pageScale),
      _pageGap + _pageCardMargin * 2,
      _pageGap + _pageCardMargin,
    );

    final pageSize = pages[pageIndex].pageSize?.toSize();
    if (pageSize == null) return null;

    final pageTop = _pageScrollOffsetForScale(pageIndex, pageScale);
    final displayHeight = _pageDisplayHeightForScale(pageIndex, pageScale);
    if (displayHeight <= 0) return null;

    return _TopScrollPosition(
      pageIndex: pageIndex,
      pageY: ((scrollOffset - pageTop) / displayHeight) * pageSize.height,
    );
  }

  void _restoreTopScrollPosition(
    _TopScrollPosition? position, {
    required double scale,
  }) {
    if (position == null || !_pagesScrollController.hasClients) return;

    final pages = _file?.pages ?? <XppPage>[];
    if (position.pageIndex < 0 || position.pageIndex >= pages.length) return;

    final pageSize = pages[position.pageIndex].pageSize?.toSize();
    if (pageSize == null || pageSize.height <= 0) return;

    final pageTop = _pageScrollOffsetForScale(position.pageIndex, scale);
    final displayHeight = _pageDisplayHeightForScale(position.pageIndex, scale);
    final target = pageTop + (position.pageY / pageSize.height) * displayHeight;
    final vertical = _pagesScrollController.position;
    final clampedTarget = max(vertical.minScrollExtent, target).toDouble();
    if (clampedTarget != vertical.pixels) {
      _pagesScrollController.jumpTo(clampedTarget);
    }
  }

  double _pageDisplayWidth(double viewportWidth) {
    return _pageDisplayWidthForScale(viewportWidth, pageScale);
  }

  double _pageDisplayWidthForScale(double viewportWidth, double scale) {
    return max(
          1.0,
          viewportWidth - (_pageHorizontalPadding + _pageCardMargin) * 2,
        ) *
        scale;
  }

  double _pageDisplayHeightForScale(int pageIndex, double scale) {
    final pages = _file?.pages ?? <XppPage>[];
    if (pageIndex < 0 || pageIndex >= pages.length) return 0;
    return _pageDisplayWidthForScale(_lastViewportWidth, scale) /
        pages[pageIndex].pageSize!.ratio;
  }

  void _refreshPageStack(int pageIndex, XppPage page) {
    for (final layer in page.layers ?? <XppLayer>[]) {
      _selectionIndexes.remove(layer);
    }
    _pageStackKeys[pageIndex]?.currentState?.setPageData(page);
  }

  Future<Uint8List> _currentPagePng() async {
    var state = _currentPageStackKey.currentState;
    if (state != null) return state.toPng();

    _scrollToPage(currentPage, animated: false);
    await WidgetsBinding.instance.endOfFrame;
    state = _currentPageStackKey.currentState;
    if (state == null) {
      throw StateError('Current page is not available for export.');
    }
    return state.toPng();
  }

  void _addContentToPage(int pageIndex, XppContent? newContent) {
    if (newContent == null) return;
    _addContentsToPage(pageIndex, [newContent]);
  }

  void _addContentsToPage(int pageIndex, List<XppContent> newContents) {
    if (_transferring) return;
    if (newContents.isEmpty) return;
    _activatePageForEditing(pageIndex);

    /// TODO: manage layers
    final page = _file!.pages![pageIndex];
    final layer = page.layers!.last;
    setState(() {
      final content = List<XppContent?>.from(layer.content!);
      final start = content.length;
      content.addAll(newContents);
      layer.content = content;
      _undoStack.add(
        _UndoEntry([
          for (var i = 0; i < newContents.length; i++)
            _LayerOperation.added(
              page: page,
              layer: layer,
              content: newContents[i],
              index: start + i,
            ),
        ]),
      );
      _markDirty();
    });
    for (final content in newContents) {
      _eraserIndexes[layer]?.add(content);
    }

    _refreshPageStack(pageIndex, page);
  }

  bool get _isDirty => filePath == null || _revision != _savedRevision;

  void _markDirty() {
    _revision++;
    _recordDraftActivity();
  }

  void _recordDraftActivity() {
    if (_transferring) return;
    _strokeRasterPolicy.noteActivity();
    _draftActivityGeneration++;
    _draftTimer?.cancel();
    _draftTimer = null;
    if (!kIsWeb && _isDirty && _draftActivePointers.isEmpty) {
      final generation = _draftActivityGeneration;
      _draftTimer = Timer(const Duration(seconds: 2), () {
        _draftTimer = null;
        _checkpointDraft(idleGeneration: generation);
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      _cancelPageNavigation();
      if (_pinchZoomActive) _handlePinchZoomEnd();
      _supersedeViewportCorrection();
      _viewportPinchZooming = false;
      _viewportPinchAccepted = false;
      _lastViewportPinchDistance = null;
      _lastViewportPinchFocalPoint = null;
      _viewportTouchPositions.clear();
      _resetFirstPan();
      _stylusPolicy.interrupt();
      for (final key in _pointerListenerKeys.values) {
        key.currentState?.resetInput();
      }
      for (final controller in [
        _pagesScrollController,
        _pagesHorizontalScrollController,
      ]) {
        if (controller.hasClients) controller.jumpTo(controller.offset);
      }
      _draftActivePointers.clear();
      _draftTimer?.cancel();
      _draftTimer = null;
      _checkpointDraft();
    }
  }

  void _checkpointDraft({int? idleGeneration}) {
    if (_transferring) return;
    final cacheGeneration = NotebookCache.instance.generation;
    final notebook = _file?.storageNotebook;
    final cacheToken = notebook == null
        ? null
        : NotebookCache.instance.tokenFor(notebook);
    if (kIsWeb || !_isDirty || _revision == _draftRevision || _file == null)
      return;
    _draftWork = _draftWork
        .then((_) async {
          await _pendingErase;
          if (idleGeneration != null &&
              (idleGeneration != _draftActivityGeneration ||
                  _draftActivePointers.isNotEmpty))
            return;
          if (!_isDirty || _revision == _draftRevision || _file == null) return;
          final revision = _revision;
          final file = _file!;
          final bytes = await file.toUint8ListAsync();
          await DraftRecovery.save(
            RecoveryDraft(
              id: _draftId,
              bytes: bytes,
              page: currentPage,
              title: file.title,
              originalPath: filePath ?? widget.recoveryOriginalPath,
              backendId: file.storageNotebook?.backendId,
              cachedOrigin: file.openedFromCache,
              sourceDigest: file.cloudSourceDigest,
            ),
          );
          _hasRecoveryDraft = true;
          _draftRevision = revision;
          if (cacheToken != null)
            unawaited(
              file.cacheSnapshot(
                bytes,
                dirty: true,
                page: currentPage,
                expectedGeneration: cacheGeneration,
                cacheToken: cacheToken,
              ),
            );
        })
        .catchError((Object error) {
          debugPrint('Could not save recovery draft: $error');
          if (mounted) {
            ScaffoldMessenger.maybeOf(context)?.showSnackBar(
              SnackBar(content: Text(S.of(context).recoverySaveFailed)),
            );
          }
        });
  }

  Future<void> _removeDraft() async {
    _draftTimer?.cancel();
    _draftTimer = null;
    await _draftWork;
    if (_hasRecoveryDraft) await DraftRecovery.remove(_draftId);
    _hasRecoveryDraft = false;
    _draftRevision = -1;
  }

  Future<bool> _confirmLeave() async {
    await _pendingErase;
    if (!mounted) return false;
    if (savingFile) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('The notebook is still saving. Please wait.'),
        ),
      );
      return false;
    }
    if (!_isDirty) return true;

    final action = await showDialog<_UnsavedChangesAction>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save changes?'),
        content: const Text('This document has unsaved changes.'),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.of(context).pop(_UnsavedChangesAction.cancel),
            child: Text(S.of(context).cancel),
          ),
          TextButton(
            onPressed: () =>
                Navigator.of(context).pop(_UnsavedChangesAction.discard),
            child: const Text('Discard'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.of(context).pop(_UnsavedChangesAction.save),
            child: Text(S.of(context).save),
          ),
        ],
      ),
    );

    switch (action) {
      case _UnsavedChangesAction.save:
        return saveFile();
      case _UnsavedChangesAction.discard:
        try {
          await _removeDraft();
          await _file?.discardCachedEdits();
          return true;
        } catch (error) {
          debugPrint('Could not remove recovery draft: $error');
          return false;
        }
      case _UnsavedChangesAction.cancel:
      case null:
        return false;
    }
  }

  Future<bool> _showTitleDialog({
    ValueChanged<NotebookStorage>? onStorageChanged,
    NotebookStorage? selectedStorage,
  }) async {
    final now = DateTime.now();
    final suggestedTitle =
        '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}_'
        '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}_Notes';
    return await showDialog<bool>(
          context: context,
          builder: (context) {
            TextEditingController titleController = TextEditingController(
              text: _file!.title ?? suggestedTitle,
            );
            return StatefulBuilder(
              builder: (context, setDialogState) => AlertDialog(
                title: Text(S.of(context).setDocumentTitle),
                content: Padding(
                  padding: const EdgeInsets.only(left: 8, right: 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        autofocus: true,
                        controller: titleController,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(),
                          labelText: S.of(context).newTitle,
                        ),
                      ),
                      if (onStorageChanged != null)
                        DropdownButtonFormField<NotebookStorage>(
                          initialValue: selectedStorage,
                          decoration: InputDecoration(
                            labelText: S.of(context).storageBackend,
                          ),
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
                                        : backend.id == localNotebookStorage.id
                                        ? S.of(context).localStorage
                                        : backend is NextcloudStorage
                                        ? 'Nextcloud'
                                        : backend is GoogleDriveStorage
                                        ? 'Google Drive'
                                        : backend.id,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null)
                              setDialogState(() {
                                selectedStorage = value;
                                onStorageChanged(value);
                              });
                          },
                        ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(S.of(context).cancel),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _file!.title = titleController.text;
                        _markDirty();
                      });
                      Navigator.of(context).pop(true);
                    },
                    child: Text(S.of(context).apply),
                  ),
                ],
              ),
            );
          },
        ) ??
        false;
  }

  Widget _buildZoomControls(BuildContext context) {
    return Tooltip(
      message: '${(pageScale * 100).round()} %',
      child: SizedBox(
        height: 64,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.remove),
              color: Theme.of(context).colorScheme.onSurface,
              onPressed: () {
                _setScale(pageScale - 0.1);
              },
            ),
            IconButton(
              icon: Icon(Icons.fit_screen),
              color: Theme.of(context).colorScheme.onSurface,
              tooltip: 'Fit width',
              onPressed: _fitPageToWidth,
            ),
            IconButton(
              icon: Icon(Icons.add),
              color: Theme.of(context).colorScheme.onSurface,
              onPressed: () {
                _setScale(pageScale + 0.1);
              },
            ),
          ],
        ),
      ),
    );
  }

  void setDefaultDeviceIfNotSet({PointerDeviceKind? kind}) {
    if (!_toolData.keys.contains(kind)) {
      EditingTool tool;
      switch (kind) {
        case PointerDeviceKind.touch:
          tool = EditingTool.MOVE;
          break;
        case PointerDeviceKind.invertedStylus:
          tool = EditingTool.ERASER;
          break;
        case PointerDeviceKind.stylus:
          tool = EditingTool.STYLUS;
          break;
        case PointerDeviceKind.mouse:
          tool = EditingTool.SELECT;
          break;
        default:
          tool = EditingTool.MOVE;
          break;
      }
      _toolData[kind] = tool;
    }
  }

  void _handleDeviceChange({int? device, PointerDeviceKind? kind}) {
    if (_stylusPolicy.stylusActive && _isNonStylusPointerKind(kind)) return;
    final hadDeviceTool = _toolData.keys.contains(kind);
    final deviceChanged = _currentDevice != kind;

    setDefaultDeviceIfNotSet(kind: kind);

    if (!deviceChanged && hadDeviceTool) return;

    setState(() {
      _currentDevice = kind;
      if (_activeTool != EditingTool.SELECT) {
        _selectedContents = {};
      }
    });
    _editingToolbarKey.currentState!.setState(() {
      _editingToolbarKey.currentState!.currentDevice = kind;
      _setZoomableState();
    });
  }

  void _setZoomableState() {
    _canPanViewportListenable.value = _canPanViewport;
  }

  void _scheduleInputModeRefresh() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setDefaultDeviceIfNotSet(kind: _currentDevice);
      _setZoomableState();
    });
  }

  EditingTool? get _activeTool => _toolData[_currentDevice];

  ScrollPhysics get _viewportScrollPhysics =>
      _canPanViewport && !_pinchZoomActive && !_viewportPinchZooming
      ? const ClampingScrollPhysics()
      : const NeverScrollableScrollPhysics();

  bool get _canPanViewport {
    if (_suppressPalmInput || _stylusPolicy.hasRejectedTouches) return false;
    return _activeTool == EditingTool.MOVE ||
        (drawWithStylusOnly && _isNonStylusPointerKind(_currentDevice));
  }

  bool _isNonStylusPointerKind(PointerDeviceKind? kind) {
    return kind != PointerDeviceKind.stylus &&
        kind != PointerDeviceKind.invertedStylus;
  }

  void _setScale(double newZoom) {
    newZoom = max(.1, min(5, newZoom));
    if (newZoom == pageScale) return;
    if (_viewportPinchZooming) return;
    _cancelPageNavigation();
    _supersedeViewportCorrection();

    _noteViewportInteraction();
    _backgroundRenderCommitTimer?.cancel();
    _zoomAnimationController.stop();
    _zoomTopScrollPosition = _currentTopScrollPosition();
    _zoomAnimation = Tween<double>(begin: pageScale, end: newZoom).animate(
      CurvedAnimation(parent: _zoomAnimationController, curve: Curves.easeOut),
    );
    _pinchZoomActive = false;
    _backgroundRenderScale = newZoom;
    _strokeRasterScale = newZoom;
    _zoomAnimationController.addStatusListener(_finishZoomAnimationIfDone);
    _zoomAnimationController.forward(from: 0);
  }

  void _finishZoomAnimationIfDone(AnimationStatus status) {
    if (status != AnimationStatus.completed &&
        status != AnimationStatus.dismissed) {
      return;
    }
    _zoomAnimationController.removeStatusListener(_finishZoomAnimationIfDone);
    final animation = _zoomAnimation;
    if (animation == null) return;
    pageScale = animation.value;
    _viewportScale.value = pageScale;
    setState(() {});
  }

  void _handlePinchZoomStart(Offset globalFocalPoint) {
    _cancelPageNavigation();
    _supersedeViewportCorrection();
    _noteViewportInteraction();
    _backgroundRenderCommitTimer?.cancel();
    _zoomAnimationController.stop();
    _zoomAnimation = null;
    _zoomTopScrollPosition = null;
    _capturePinchAnchor(globalFocalPoint);
    setState(() => _pinchZoomActive = true);
  }

  Offset? _viewportLocalPoint(Offset globalPoint) {
    final box = _pagesViewportKey.currentContext?.findRenderObject();
    return box is RenderBox ? box.globalToLocal(globalPoint) : null;
  }

  double _pageLeftForScale(double scale) => max(
    _pageHorizontalPadding + _pageCardMargin,
    (_lastViewportWidth -
            _pageDisplayWidthForScale(_lastViewportWidth, scale)) /
        2,
  );

  void _capturePinchAnchor(Offset globalPoint) {
    final local = _viewportLocalPoint(globalPoint);
    final pages = _file?.pages;
    if (local == null ||
        pages == null ||
        pages.isEmpty ||
        !_pagesScrollController.hasClients)
      return;
    final y = _pagesScrollController.offset + local.dy;
    final index = _geometry.pageAt(
      y,
      _pageDisplayWidth(_lastViewportWidth),
      _pageGap + _pageCardMargin * 2,
      _pageGap + _pageCardMargin,
    );
    final top = _pageScrollOffset(index);
    final x =
        (_pagesHorizontalScrollController.hasClients
            ? _pagesHorizontalScrollController.offset
            : 0) +
        local.dx;
    _pinchAnchor = _PinchAnchor(
      page: pages[index],
      fraction: Offset(
        (x - _pageLeftForScale(pageScale)) /
            _pageDisplayWidth(_lastViewportWidth),
        (y - top) / _pageDisplayHeightForScale(index, pageScale),
      ),
    );
    _pinchFocalPoint = globalPoint;
  }

  void _applyPinchAnchor({bool clampToLayout = false}) {
    final anchor = _pinchAnchor;
    final focal = _pinchFocalPoint;
    if (anchor == null || focal == null) return;
    final index = _geometry.indexOf(anchor.page);
    final local = _viewportLocalPoint(focal);
    if (index < 0 || local == null) return;
    void jump(ScrollController controller, double target) {
      if (!controller.hasClients) return;
      final position = controller.position;
      target = max(position.minScrollExtent, target);
      if (clampToLayout) target = min(position.maxScrollExtent, target);
      if (position.pixels != target) controller.jumpTo(target);
    }

    jump(
      _pagesScrollController,
      _pageScrollOffset(index) +
          anchor.fraction.dy * _pageDisplayHeightForScale(index, pageScale) -
          local.dy,
    );
    jump(
      _pagesHorizontalScrollController,
      _pageLeftForScale(pageScale) +
          anchor.fraction.dx * _pageDisplayWidth(_lastViewportWidth) -
          local.dx,
    );
  }

  void _schedulePinchCorrection() {
    if (_pinchCorrectionScheduled) return;
    _pinchCorrectionScheduled = true;
    final generation = _pinchGeneration;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || generation != _pinchGeneration) return;
      _pinchCorrectionScheduled = false;
      _applyPinchAnchor(clampToLayout: true);
    });
  }

  // All new viewport operations supersede outstanding anchor corrections,
  // including corrections queued by an already-ended pinch.
  void _supersedeViewportCorrection() {
    _pinchGeneration++;
    _pinchCorrectionScheduled = false;
    _pinchAnchor = null;
    _pinchFocalPoint = null;
    final wasAnimating = _zoomAnimationController.isAnimating;
    _zoomAnimationController.stop();
    _zoomAnimation = null;
    _zoomTopScrollPosition = null;
    if (wasAnimating) {
      setState(() {
        _backgroundRenderScale = pageScale;
        _strokeRasterScale = pageScale;
      });
    }
  }

  void _handlePinchZoomUpdate({
    required double scaleDelta,
    required Offset globalFocalPoint,
    required Offset globalFocalDelta,
  }) {
    if (!_pinchZoomActive || scaleDelta <= 0 || !scaleDelta.isFinite) return;

    final nextScale = max(.1, min(5.0, pageScale * scaleDelta));
    if (nextScale == pageScale && globalFocalDelta == Offset.zero) return;

    _noteViewportInteraction();
    _pinchFocalPoint = globalFocalPoint;
    pageScale = nextScale;
    _viewportScale.value = nextScale;
    _applyPinchAnchor();
    _schedulePinchCorrection();
  }

  void _handlePinchZoomEnd() {
    if (!_pinchZoomActive) return;
    setState(() {
      _pinchZoomActive = false;
      _strokeRasterScale = pageScale;
    });
    _noteViewportInteraction();
    _scheduleBackgroundRenderScaleCommit();
    final generation = _pinchGeneration;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || generation != _pinchGeneration) return;
      _clampHorizontalScroll();
    });
  }

  void _scheduleBackgroundRenderScaleCommit() {
    _backgroundRenderCommitTimer?.cancel();
    _backgroundRenderCommitTimer = Timer(_backgroundRenderCommitDelay, () {
      if (!mounted) return;
      if (_pinchZoomActive) return;
      if (_backgroundRenderScale == pageScale) return;
      setState(() => _backgroundRenderScale = pageScale);
      _schedulePdfBackgroundPrefetch();
    });
  }

  void _handleZoomAnimationTick() {
    final animation = _zoomAnimation;
    if (animation == null) return;

    final nextScale = animation.value;
    pageScale = nextScale;
    _viewportScale.value = nextScale;
    _restoreTopScrollPosition(_zoomTopScrollPosition, scale: nextScale);
    _noteViewportInteraction();
    final generation = _pinchGeneration;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || generation != _pinchGeneration) return;
      _clampHorizontalScroll();
    });
  }

  void _fitPageToWidth() {
    _setScale(1.0);
  }

  void _eraseContentAt({Offset? coordinates, double? radius}) {
    if (coordinates == null) return;
    _eraseContentAlongPath(coordinates: [coordinates], radius: radius);
  }

  void _switchToPage(int pageIndex) {
    final pages = _file?.pages;
    if (pages == null || pages.isEmpty) return;
    if (pageIndex < 0 || pageIndex >= pages.length) return;

    _setCurrentPage(pageIndex);
    _scrollToPage(pageIndex);
  }

  void _addPageAfterCurrent() {
    if (_transferring) return;
    setState(() {
      currentPage++;
      _selectedContents = {};
      _invalidateEraserIndex();
      final inserted = XppPage.empty(background: Colors.white);
      _file!.pages!.insert(currentPage, inserted);
      _undoStack.add(
        _UndoEntry.custom(inserted, () {
          _file!.pages!.remove(inserted);
          currentPage = currentPage.clamp(0, _file!.pages!.length - 1).toInt();
        }),
      );
      _clearPageWidgetKeys();
      _markDirty();
    });
    _rememberCurrentPage();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scrollToPage(currentPage);
    });
  }

  Future<void> _deletePage(int pageIndex) async {
    if (_transferring) return;
    final target = _file!.pages![pageIndex];
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(S.of(dialogContext).deletePage),
        content: Text(
          'Delete page ${pageIndex + 1}? You can undo this action.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(S.of(dialogContext).cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(S.of(dialogContext).deletePage),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true || _transferring) return;
    pageIndex = _file!.pages!.indexOf(target);
    if (pageIndex < 0) return;
    setState(() {
      final pages = _file!.pages!;
      final removed = pages.removeAt(pageIndex);
      XppPage? placeholder;
      _selectedContents = {};
      _invalidateEraserIndex();
      if (currentPage >= pages.length) {
        currentPage = pages.length - 1;
      }
      if (pages.isEmpty) {
        placeholder = XppPage.empty(background: Colors.white);
        pages.add(placeholder);
        currentPage = 0;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(S.of(context).thereWereNoMorePagesWeAddedOne)),
        );
      }
      _undoStack.add(
        _UndoEntry.custom(removed, () {
          if (placeholder != null) pages.remove(placeholder);
          pages.insert(pageIndex.clamp(0, pages.length).toInt(), removed);
          currentPage = pageIndex;
        }),
      );
      _clearPageWidgetKeys();
      _markDirty();
    });
    _rememberCurrentPage();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scrollToPage(currentPage, animated: false);
    });
  }

  void _showBackgroundSettings() {
    showModalBottomSheet(
      elevation: 16,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      context: context,
      builder: (context) => ToolBoxBottomSheet(
        onPdfBackgroundChange: _changeBackgroundWithPdf,
        onBackgroundChange: (newBackground) {
          final page = _file!.pages![currentPage];
          final oldBackground = page.background;
          newBackground.size = page.pageSize;
          setState(() {
            page.background = newBackground;
            _undoStack.add(
              _UndoEntry.custom(page, () {
                page.background = oldBackground;
              }),
            );
            _markDirty();
          });
        },
      ),
    );
  }

  bool get _canCreateAnnotationMarginCopy =>
      !savingFile &&
      !_transferring &&
      !_erasing &&
      _draftActivePointers.isEmpty &&
      _file?.pages?.isNotEmpty == true;

  Future<void> _createAnnotationMarginCopy() async {
    if (!_canCreateAnnotationMarginCopy) return;
    final source = _file!;
    final s = S.of(context);
    if (kIsWeb && source.pdfReferences.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.annotationMarginsWebPdfUnsupported)),
      );
      return;
    }
    final options = await showDialog<AnnotationMarginOptions>(
      context: context,
      builder: (_) =>
          AnnotationMarginsDialog(hasPdf: source.pdfReferences.isNotEmpty),
    );
    if (!mounted || options == null || !_canCreateAnnotationMarginCopy) return;
    await _pendingErase;
    if (!mounted || !_canCreateAnnotationMarginCopy) return;
    final initialPage = currentPage;
    setState(() => _transferring = true);
    XppFile? copy;
    try {
      copy = await runWithLoadingFileDialog(
        context,
        () => const AnnotationMarginService().createCopy(
          source,
          options,
          resolvePdf: (background) =>
              source.readBackgroundPdf(context, background),
          onUnavailable: showMissingFileDialog,
          persistPdf: options.saveBackgroundSeparately
              ? (pdf) async {
                  final path = await pdf.exportToStorage();
                  if (path == null) throw const XppFilePickerCancelled();
                  return path;
                }
              : null,
        ),
      );
    } on XppFilePickerCancelled {
      // Cancelling PDF relinking leaves the original notebook untouched.
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${s.annotationMarginsFailed} $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _transferring = false);
        if (_isDirty) _recordDraftActivity();
      }
    }
    if (!mounted || copy == null) return;
    // Keep the original route (including unsaved edits) intact. The new route
    // has no storage identity and uses the ordinary save and recovery flows.
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CanvasPage(
          file: copy,
          initialPage: initialPage,
          checkpointOnOpen: true,
        ),
      ),
    );
  }

  Future<void> _changeBackgroundWithPdf() async {
    final targetPage = _file!.pages![currentPage];
    final placement = await showDialog<_PdfBackgroundPlacement>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Import PDF backgrounds'),
        content: const Text(
          'Insert the PDF as new pages, or replace existing page backgrounds '
          'starting at the current page?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(S.of(dialogContext).cancel),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, _PdfBackgroundPlacement.replace),
            child: const Text('Replace backgrounds'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, _PdfBackgroundPlacement.insert),
            child: const Text('Insert new pages'),
          ),
        ],
      ),
    );
    if (!mounted || placement == null) return;
    late final XppPickedFile pdf;
    try {
      pdf = await XppPickedFile.importFromStorage(
        type: XppFilePickType.custom,
        fileExtension: 'pdf',
      );
    } on XppFilePickerCancelled {
      return;
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${S.of(context).errorOpeningFile}$error')),
      );
      return;
    }
    if (!mounted) return;

    await runWithLoadingFileDialog(context, () async {
      final pageSizes = await pdfPageSizes(pdf);
      final pdfPath = pdf.path ?? await pdf.saveToTemporaryPath();
      if (!mounted) return;
      final targetIndex = _file!.pages!.indexOf(targetPage);
      if (targetIndex < 0 || _transferring) return;

      setState(() {
        final pages = _file!.pages!;
        final previousPage = targetIndex;
        final previousBackgrounds = <XppPage, XppBackground?>{};
        final previousSizes = <XppPage, XppPageSize?>{};
        final insertedPages = <XppPage>[];
        for (var i = 0; i < pageSizes.length; i++) {
          final index = placement == _PdfBackgroundPlacement.insert
              ? previousPage + 1 + i
              : previousPage + i;
          final reuse =
              placement == _PdfBackgroundPlacement.replace &&
              index < pages.length;
          final page = reuse
              ? pages[index]
              : XppPage.empty(background: Colors.white);
          if (reuse) {
            previousBackgrounds[page] = page.background;
            previousSizes[page] = page.pageSize;
          }
          resizePageForPdfIfEmpty(page, pageSizes[i]);
          page.background = XppBackgroundPdf(
            onUnavailable: (context, String? path) async =>
                XppPickedFile.fromInternalPath(path: pdfPath),
            filename: pdfPath,
            page: i + 1,
          );
          if (!reuse) {
            pages.insert(index.clamp(0, pages.length).toInt(), page);
            insertedPages.add(page);
          }
        }

        _undoStack.add(
          _UndoEntry.custom(pages[previousPage], () {
            for (final entry in previousBackgrounds.entries) {
              entry.key.background = entry.value;
              entry.key.pageSize = previousSizes[entry.key];
            }
            for (final page in insertedPages) pages.remove(page);
            currentPage = previousPage;
          }),
        );
        if (placement == _PdfBackgroundPlacement.insert &&
            insertedPages.isNotEmpty) {
          currentPage = previousPage + 1;
        }

        if (currentPage >= _file!.pages!.length) {
          currentPage = _file!.pages!.length - 1;
        }
        _selectedContents = {};
        _invalidateEraserIndex();
        _clearPageWidgetKeys();
        _markDirty();
      });

      _refreshPageStack(currentPage, _file!.pages![currentPage]);
      _schedulePdfBackgroundPrefetch();
    });
  }

  bool get _canUndo => _undoStack.isNotEmpty;

  void _undoLastOperation() {
    if (_transferring) return;
    if (_undoStack.isEmpty) return;

    final undoEntry = _undoStack.removeLast();
    if (undoEntry.customUndo != null) {
      setState(() {
        undoEntry.customUndo!();
        _selectedContents = {};
        _invalidateEraserIndex();
        _clearPageWidgetKeys();
        _markDirty();
      });
      _rememberCurrentPage();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scrollToPage(currentPage, animated: false);
      });
      return;
    }
    setState(() {
      for (final operation in undoEntry.operations.reversed) {
        operation.undo();
      }
      if (undoEntry.page == _file!.pages![currentPage]) {
        final remainingContents =
            undoEntry.page.layers
                ?.expand((layer) => layer.content ?? <XppContent?>[])
                .whereType<XppContent>()
                .toSet() ??
            <XppContent>{};
        _selectedContents = _selectedContents.intersection(remainingContents);
      }
      _invalidateEraserIndex();
      _markDirty();
    });

    if (undoEntry.page == _file!.pages![currentPage]) {
      _refreshPageStack(currentPage, undoEntry.page);
    }
  }

  void _replaceContent(
    XppLayer layer,
    XppContent oldContent,
    XppContent newContent,
  ) {
    final page = _file!.pages![currentPage];
    final content = List<XppContent?>.from(layer.content ?? []);
    final index = content.indexWhere((item) => identical(item, oldContent));
    if (index == -1) return;

    setState(() {
      content[index] = newContent;
      layer.content = content;
      if (_selectedContents.contains(oldContent)) {
        _selectedContents = {
          ..._selectedContents.where(
            (content) => !identical(content, oldContent),
          ),
          newContent,
        };
      }
      _undoStack.add(
        _UndoEntry([
          _LayerOperation.removed(
            page: page,
            layer: layer,
            content: oldContent,
            index: index,
          ),
          _LayerOperation.added(
            page: page,
            layer: layer,
            content: newContent,
            index: index,
          ),
        ]),
      );
      _invalidateEraserIndex();
      _markDirty();
    });
    _refreshPageStack(currentPage, page);
  }

  void _selectContent(XppLayer _, XppContent content) {
    if (_activeTool != EditingTool.SELECT) return;
    setState(() => _selectedContents = {content});
  }

  void _selectRegion(Rect? region) {
    if (_activeTool != EditingTool.SELECT || region == null) return;

    final selected = <XppContent>{};
    for (final layer in _file!.pages![currentPage].layers ?? <XppLayer>[]) {
      final index = _selectionIndexes.putIfAbsent(
        layer,
        () => ContentSpatialIndex(layer.content ?? []),
      );
      selected.addAll(index.query(region));
    }

    if (!setEquals(_selectedContents, selected)) {
      setState(() => _selectedContents = selected);
    }
  }

  void _clearSelection() {
    if (_activeTool != EditingTool.SELECT || _selectedContents.isEmpty) return;
    _cancelSelectionMove();
    setState(() => _selectedContents = {});
  }

  void _deleteSelection() {
    if (_transferring) return;
    if (_activeTool != EditingTool.SELECT || _selectedContents.isEmpty) return;

    final page = _file!.pages![currentPage];
    final operations = <_LayerOperation>[];

    for (final layer in page.layers ?? <XppLayer>[]) {
      final content = layer.content ?? <XppContent?>[];
      final updatedContent = <XppContent?>[];
      var deletedFromLayer = false;

      for (var index = 0; index < content.length; index++) {
        final item = content[index];
        if (item == null || !_selectedContents.contains(item)) {
          updatedContent.add(item);
          continue;
        }

        operations.add(
          _LayerOperation.removed(
            page: page,
            layer: layer,
            content: item,
            index: index,
          ),
        );
        deletedFromLayer = true;
      }

      if (deletedFromLayer) layer.content = updatedContent;
    }

    if (operations.isEmpty) return;

    setState(() {
      _undoStack.add(_UndoEntry(operations));
      _selectedContents = {};
      _invalidateEraserIndex();
      _markDirty();
    });
    _refreshPageStack(currentPage, page);
  }

  void _duplicateSelection() {
    if (_transferring) return;
    if (_activeTool != EditingTool.SELECT || _selectedContents.isEmpty) return;

    final page = _file!.pages![currentPage];
    final duplicates = duplicateSelectedContents(page, _selectedContents);
    if (duplicates.isEmpty) return;

    setState(() {
      _addCopiesToUndoStack(page, duplicates);
      _selectedContents = duplicates
          .map((duplicate) => duplicate.content)
          .toSet();
      _copiedContents = duplicates
          .map(
            (duplicate) => (
              layer: duplicate.layer,
              content: duplicate.content.translatedBy(Offset.zero),
            ),
          )
          .toList();
      _invalidateEraserIndex();
      _markDirty();
    });
    _refreshPageStack(currentPage, page);
  }

  bool _canPasteSelection(XppPage page) {
    final copiedContents = _copiedContents;
    if (copiedContents == null || copiedContents.isEmpty) return false;
    final layers = page.layers ?? <XppLayer>[];
    return copiedContents.every((copied) => layers.contains(copied.layer));
  }

  Rect? _visibleCurrentPageBounds(XppPage page) {
    final viewport = _pagesViewportKey.currentContext?.findRenderObject();
    final pageBox = _pointerListenerKeys[currentPage]?.currentContext
        ?.findRenderObject();
    if (viewport is! RenderBox || pageBox is! RenderBox) return null;

    final viewportInPage = Rect.fromPoints(
      pageBox.globalToLocal(viewport.localToGlobal(Offset.zero)),
      pageBox.globalToLocal(
        viewport.localToGlobal(viewport.size.bottomRight(Offset.zero)),
      ),
    );
    final visible = viewportInPage.intersect(Offset.zero & pageBox.size);
    if (visible.isEmpty) return null;

    final pageSize = page.pageSize!.toSize();
    return Rect.fromLTRB(
      visible.left * pageSize.width / pageBox.size.width,
      visible.top * pageSize.height / pageBox.size.height,
      visible.right * pageSize.width / pageBox.size.width,
      visible.bottom * pageSize.height / pageBox.size.height,
    );
  }

  void _pasteSelection() {
    if (_transferring) return;
    final page = _file!.pages![currentPage];
    final copiedContents = _copiedContents;
    if (copiedContents == null || !_canPasteSelection(page)) return;

    final visiblePageBounds = _visibleCurrentPageBounds(page);
    if (visiblePageBounds == null) return;
    Rect? copiedBounds;
    for (final copied in copiedContents) {
      final bounds = copied.content.selectionBounds;
      if (bounds == null || bounds.isEmpty) continue;
      copiedBounds = copiedBounds?.expandToInclude(bounds) ?? bounds;
    }
    if (copiedBounds == null) return;
    final pageSize = page.pageSize!.toSize();
    final offset = pasteOffsetForVisiblePage(
      copiedBounds,
      visiblePageBounds,
      Offset.zero & pageSize,
    );

    final pasted = pasteCopiedContents(page, copiedContents, offset: offset);
    if (pasted.isEmpty) return;

    setState(() {
      _addCopiesToUndoStack(page, pasted);
      _selectedContents = pasted.map((copy) => copy.content).toSet();
      _copiedContents = pasted
          .map(
            (copy) => (
              layer: copy.layer,
              content: copy.content.translatedBy(Offset.zero),
            ),
          )
          .toList();
      _invalidateEraserIndex();
      _markDirty();
    });
    _refreshPageStack(currentPage, page);
  }

  void _addCopiesToUndoStack(
    XppPage page,
    List<({XppLayer layer, XppContent content, int index})> copies,
  ) {
    _undoStack.add(
      _UndoEntry(
        copies
            .map(
              (copy) => _LayerOperation.added(
                page: page,
                layer: copy.layer,
                content: copy.content,
                index: copy.index,
              ),
            )
            .toList(),
      ),
    );
  }

  bool _shouldMoveSelection(Offset position) {
    if (_activeTool != EditingTool.SELECT || _selectedContents.isEmpty) {
      return false;
    }

    return _selectedContents.any((content) {
      final bounds = content.selectionBounds;
      return bounds != null && bounds.inflate(6).contains(position);
    });
  }

  void _moveSelection(Offset delta, {bool done = false}) {
    if (_transferring) return;
    if (_activeTool != EditingTool.SELECT || _selectedContents.isEmpty) return;

    _selectionMoveOriginals ??= _selectionMoveStartData();
    _selectionTranslation.value += delta;
    if (!done) return;
    final total = _selectionTranslation.value;
    if (total == Offset.zero) {
      _cancelSelectionMove();
      return;
    }
    final selected = <XppContent>{};
    for (final original in _selectionMoveOriginals!) {
      final content = original.layer.content!;
      if (original.index >= content.length ||
          !identical(content[original.index], original.content))
        continue;
      final translated = original.content.translatedBy(total);
      content[original.index] = translated;
      selected.add(translated);
    }
    _selectionTranslation.value = Offset.zero;
    _selectedContents = selected;
    _invalidateEraserIndex();
    _finishSelectionMove();
    _refreshPageStack(currentPage, _file!.pages![currentPage]);
  }

  void _cancelSelectionMove() {
    _selectionMoveOriginals = null;
    _selectionTranslation.value = Offset.zero;
  }

  List<_SelectionMoveOriginal> _selectionMoveStartData() {
    final originals = <_SelectionMoveOriginal>[];
    final page = _file!.pages![currentPage];

    for (final layer in page.layers ?? <XppLayer>[]) {
      final content = layer.content ?? <XppContent?>[];
      for (var index = 0; index < content.length; index++) {
        final item = content[index];
        if (item == null || !_selectedContents.contains(item)) continue;
        originals.add(
          _SelectionMoveOriginal(
            page: page,
            layer: layer,
            content: item,
            index: index,
          ),
        );
      }
    }

    return originals;
  }

  void _finishSelectionMove() {
    final originals = _selectionMoveOriginals;
    _selectionMoveOriginals = null;
    if (originals == null || originals.isEmpty) return;

    final operations = <_LayerOperation>[];
    for (final original in originals) {
      final movedContent = original.layer.content?[original.index];
      if (movedContent == null || identical(movedContent, original.content)) {
        continue;
      }
      operations.add(
        _LayerOperation.removed(
          page: original.page,
          layer: original.layer,
          content: original.content,
          index: original.index,
        ),
      );
      operations.add(
        _LayerOperation.added(
          page: original.page,
          layer: original.layer,
          content: movedContent,
          index: original.index,
        ),
      );
    }

    if (operations.isNotEmpty) {
      setState(() {
        _undoStack.add(_UndoEntry(operations));
        _markDirty();
      });
    }
  }

  void _eraseContentAlongPath({List<Offset>? coordinates, double? radius}) {
    if (_erasing ||
        coordinates == null ||
        coordinates.isEmpty ||
        radius == null)
      return;
    final page = _file!.pages![currentPage];
    var points = 0;
    for (final layer in page.layers ?? <XppLayer>[]) {
      for (final content in layer.content ?? <XppContent?>[]) {
        points += content is XppStroke ? content.points?.length ?? 0 : 1;
      }
    }
    final batched = points > 8192 || coordinates.length > 128;
    if (batched) setState(() => _erasing = true);
    _pendingErase = _applyEraserPath(page, coordinates, radius, batched)
        .whenComplete(() {
          _pendingErase = null;
          if (mounted && batched) setState(() => _erasing = false);
        });
  }

  Future<void> _applyEraserPath(
    XppPage page,
    List<Offset> coordinates,
    double radius,
    bool batched,
  ) async {
    final updatedLayers = <XppLayer, List<XppContent?>>{};
    var work = 0;
    final operations = <_LayerOperation>[];
    for (final layer in page.layers ?? <XppLayer>[]) {
      final eraserIndex = _eraserIndexForLayer(layer);
      final eraseCandidates = <XppContent, List<Offset>>{};
      for (final coordinate in coordinates) {
        if (batched && ++work % 128 == 0) {
          await Future<void>.delayed(Duration.zero);
          if (!mounted) return;
        }
        for (final candidate in eraserIndex.query(
          Rect.fromCircle(center: coordinate, radius: radius / 2),
        )) {
          (eraseCandidates[candidate] ??= []).add(coordinate);
        }
      }
      if (eraseCandidates.isEmpty) continue;

      final updatedContent = <XppContent?>[];
      var erasedFromLayer = false;
      for (var index = 0; index < layer.content!.length; index++) {
        final content = layer.content![index];
        if (content == null || !eraseCandidates.containsKey(content)) {
          updatedContent.add(content);
          continue;
        }

        if (batched && ++work % 32 == 0) {
          await Future<void>.delayed(Duration.zero);
          if (!mounted) return;
        }
        final delta = batched && content is XppStroke
            ? await content.eraseAlongPathBatched(
                eraseCandidates[content]!,
                radius,
              )
            : _eraseContentWithPath(
                content: content,
                coordinates: eraseCandidates[content]!,
                radius: radius,
              );
        if (!delta.affected) {
          updatedContent.add(content);
          continue;
        }

        erasedFromLayer = true;
        operations.add(
          _LayerOperation.removed(
            page: page,
            layer: layer,
            content: content,
            index: index,
          ),
        );

        for (final newContent in delta.newContent) {
          operations.add(
            _LayerOperation.added(
              page: page,
              layer: layer,
              content: newContent,
              index: updatedContent.length,
            ),
          );

          updatedContent.add(newContent);
        }
      }
      if (erasedFromLayer) updatedLayers[layer] = updatedContent;
    }

    if (!mounted || operations.isEmpty) return;
    // Publish all layers together, with one undo entry and dirty revision.
    for (final entry in updatedLayers.entries) {
      entry.key.content = entry.value;
      _eraserIndexes.remove(entry.key);
    }

    _undoStack.add(_UndoEntry(operations));
    _markDirty();
    _refreshPageStack(_file!.pages!.indexOf(page), page);
    setState(() {});
  }

  XppContentEraseData _eraseContentWithPath({
    required XppContent content,
    required List<Offset> coordinates,
    required double radius,
  }) {
    if (content is XppStroke)
      return content.eraseAlongPath(coordinates, radius);
    var remainingContent = <XppContent>[content];
    var affected = false;

    for (final coordinate in coordinates) {
      if (remainingContent.isEmpty) break;

      final nextContent = <XppContent>[];
      for (final currentContent in remainingContent) {
        final delta = currentContent.eraseWhere(
          coordinates: coordinate,
          radius: radius,
        );
        if (delta.affected) {
          affected = true;
          nextContent.addAll(delta.newContent);
        } else {
          nextContent.add(currentContent);
        }
      }
      remainingContent = nextContent;
    }

    if (!affected) return XppContentEraseData();

    return XppContentEraseData(
      affected: true,
      delete: remainingContent.isEmpty,
      newContent: remainingContent,
    );
  }

  _EraserContentIndex _eraserIndexForLayer(XppLayer layer) {
    return _eraserIndexes.putIfAbsent(
      layer,
      () => _EraserContentIndex.fromContent(layer.content),
    );
  }

  void _invalidateEraserIndex() {
    _selectionIndexes.clear();
    _eraserIndexes.clear();
  }

  void shareScreenshot() async {
    await _pendingErase;
    if (!mounted) return;
    Uint8List imageBytes = await _currentPagePng();
    if (!mounted) return;
    String fileName =
        await (XppPickedFile(
          imageBytes,
          fileExtension: '.png',
          path:
              '/export/' +
              (_file?.title ?? S.of(context).newFile) +
              ' ${currentPage + 1}' +
              '.png',
        ).exportToStorage()) ??
        '';
    if (!mounted) return;
    if (fileName.isEmpty) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(S.of(context).successfullyShared + ' ' + fileName),
      ),
    );
  }

  Future<void> exportPdf() async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    _clearSnackBars(scaffoldMessenger);
    final exportSnackBar = _showSnackBar(
      scaffoldMessenger,
      SnackBar(
        content: Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 16),
            Text(S.of(context).exportingPdf),
          ],
        ),
        duration: Duration(days: 999),
      ),
    );

    try {
      final (:pdfBytes, :fileName) = await _buildPdfExport();
      final savedPath = await XppPickedFile(
        pdfBytes,
        fileExtension: '.pdf',
        path: '/export/$fileName',
        fileName: fileName,
      ).exportToStorage();

      if (!mounted) return;
      _closeSnackBar(exportSnackBar);
      _removeCurrentSnackBar(scaffoldMessenger);
      if (savedPath == null) return;
      _showSnackBar(
        scaffoldMessenger,
        SnackBar(
          content: Text('${S.of(context).successfullySaved} ${savedPath}'),
        ),
      );
    } on PdfExportException catch (error) {
      if (!mounted) return;
      _closeSnackBar(exportSnackBar);
      _removeCurrentSnackBar(scaffoldMessenger);
      _showSnackBar(scaffoldMessenger, SnackBar(content: Text(error.message)));
    } catch (error) {
      if (!mounted) return;
      _closeSnackBar(exportSnackBar);
      _removeCurrentSnackBar(scaffoldMessenger);
      _showSnackBar(
        scaffoldMessenger,
        SnackBar(
          content: Text(
            S.of(context).unfortunatelyThereWasAnErrorSavingThisFile,
          ),
        ),
      );
    }
  }

  Future<void> sharePdf() async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    if (!_sharePdfSupported) {
      _showSnackBar(
        scaffoldMessenger,
        SnackBar(
          content: Text('PDF sharing is not supported on this platform.'),
        ),
      );
      return;
    }

    _clearSnackBars(scaffoldMessenger);
    final exportSnackBar = _showSnackBar(
      scaffoldMessenger,
      SnackBar(
        content: Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 16),
            Text(S.of(context).exportingPdf),
          ],
        ),
        duration: Duration(days: 999),
      ),
    );

    try {
      final (:pdfBytes, :fileName) = await _buildPdfExport();

      if (!mounted) return;
      _closeSnackBar(exportSnackBar);
      _removeCurrentSnackBar(scaffoldMessenger);
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              pdfBytes,
              mimeType: 'application/pdf',
              name: fileName,
            ),
          ],
        ),
      );
    } on PdfExportException catch (error) {
      if (!mounted) return;
      _closeSnackBar(exportSnackBar);
      _removeCurrentSnackBar(scaffoldMessenger);
      _showSnackBar(scaffoldMessenger, SnackBar(content: Text(error.message)));
    } catch (error) {
      if (!mounted) return;
      _closeSnackBar(exportSnackBar);
      _removeCurrentSnackBar(scaffoldMessenger);
      _showSnackBar(
        scaffoldMessenger,
        SnackBar(
          content: Text('Unfortunately, there was an error sharing the PDF.'),
        ),
      );
    }
  }

  bool get _sharePdfSupported {
    if (kIsWeb) return false;
    return switch (defaultTargetPlatform) {
      TargetPlatform.android ||
      TargetPlatform.iOS ||
      TargetPlatform.macOS ||
      TargetPlatform.windows => true,
      TargetPlatform.fuchsia || TargetPlatform.linux => false,
    };
  }

  Future<({Uint8List pdfBytes, String fileName})> _buildPdfExport() async {
    await _pendingErase;
    if (!mounted) throw StateError("Editor disposed");
    final pdfBytes = await exportPdfDocument(
      _file!,
      pdfResolver: (background) async {
        return _file!.readBackgroundPdf(context, background);
      },
    );
    final title = _file?.title ?? S.of(context).newFile;
    final fileName = annotatedPdfFileName(title);
    return (pdfBytes: pdfBytes, fileName: fileName);
  }

  void _clearSnackBars(ScaffoldMessengerState scaffoldMessenger) {
    try {
      scaffoldMessenger.removeCurrentSnackBar();
      scaffoldMessenger.clearSnackBars();
    } catch (_) {}
  }

  void _removeCurrentSnackBar(ScaffoldMessengerState scaffoldMessenger) {
    try {
      scaffoldMessenger.removeCurrentSnackBar();
    } catch (_) {}
  }

  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _showSnackBar(
    ScaffoldMessengerState scaffoldMessenger,
    SnackBar snackBar,
  ) {
    try {
      return scaffoldMessenger.showSnackBar(snackBar);
    } catch (_) {
      return null;
    }
  }

  void _closeSnackBar(
    ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? snackBar,
  ) {
    try {
      snackBar?.close();
    } catch (_) {}
  }

  Future<void> _moveNotebook() async {
    if (savingFile ||
        _transferring ||
        _draftActivePointers.isNotEmpty ||
        _file!.openedFromCache ||
        !canTransferNotebook(_file!.storage, _file!.storageNotebook))
      return;
    setState(() => _transferring = true);
    final source = _file!.storage!;
    final original = _file!.storageNotebook!;
    try {
      await _pendingErase;
      await _draftWork;
      if (!mounted) return;
      final result = await transferNotebook(context, _file!);
      if (result == null) return;
      if (result.notebook != null) {
        // Adopt even a partial move immediately. Future saves use the copy.
        filePath = result.notebook!.id;
        _savedRevision = _revision;
        await rememberTransferredNotebook(_file!, page: currentPage);
        await _removeDraft();
      }
      if (mounted) showTransferResult(context, result, source, original);
    } catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) {
        setState(() => _transferring = false);
        if (_isDirty) _recordDraftActivity();
      }
    }
  }

  Future<bool> saveFile({bool saveAs = false}) async {
    final cacheGeneration = NotebookCache.instance.generation;
    final cacheRemovalSerial = NotebookCache.instance.removalSerial;
    final originalNotebook = _file?.storageNotebook;
    final cacheToken = originalNotebook == null
        ? null
        : NotebookCache.instance.tokenFor(originalNotebook);
    await _pendingErase;
    if (!mounted) return false;
    if (savingFile || _transferring) return false;
    setState(() {
      savingFile = true;
    });
    if (_file!.requiresSeparateCopy && !saveAs) {
      final copy = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(S.of(context).notebookEditConflict),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(S.of(context).cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(S.of(context).cacheSaveCopy),
            ),
          ],
        ),
      );
      if (!mounted) return false;
      if (copy != true) {
        setState(() => savingFile = false);
        return false;
      }
      saveAs = true;
    }
    if (_file!.openedFromCache && !saveAs) {
      if (_file!.storage == null) {
        saveAs = true;
      } else {
        final choice = await confirmCachedOverwrite(context);
        if (!mounted) return false;
        if (choice == CachedSaveChoice.cancel) {
          setState(() => savingFile = false);
          return false;
        }
        saveAs = choice == CachedSaveChoice.copy;
      }
    }
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    scaffoldMessenger.removeCurrentSnackBar();
    scaffoldMessenger.clearSnackBars();
    var savingSnackBar = scaffoldMessenger.showSnackBar(
      SnackBar(
        content: Text(S.of(context).savingFile),
        duration: Duration(days: 999),
      ),
    );
    try {
      var storage =
          _file!.storage ??
          (filePath == null ? defaultNotebookStorage : localNotebookStorage);
      if (_file!.title == null) {
        final titleApplied = await _showTitleDialog(
          selectedStorage: storage,
          onStorageChanged: (value) => storage = value,
        );
        if (!titleApplied || _file!.title == null) {
          if (mounted) {
            savingSnackBar.close();
            scaffoldMessenger.removeCurrentSnackBar();
            setState(() {
              savingFile = false;
            });
          }
          return false;
        }
      } else if (saveAs || (filePath == null && kIsWeb)) {
        final selected = await showDialog<NotebookStorage>(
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
                          : backend.id == localNotebookStorage.id
                          ? S.of(dialogContext).localStorage
                          : backend is NextcloudStorage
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
        if (selected == null || !mounted) {
          if (mounted) {
            savingSnackBar.close();
            scaffoldMessenger.removeCurrentSnackBar();
            setState(() => savingFile = false);
          }
          return false;
        }
        storage = selected;
      }
      List<String>? destination;
      List<String>? destinationNames;
      if ((saveAs || filePath == null) &&
          (storage is NextcloudStorage || storage is GoogleDriveStorage)) {
        destination = await showDialog<List<String>>(
          context: context,
          builder: (_) => CloudSaveFolderDialog(
            storage: storage,
            onFolderNames: (names) => destinationNames = names,
          ),
        );
        if (destination == null || !mounted) {
          if (mounted) {
            savingSnackBar.close();
            scaffoldMessenger.removeCurrentSnackBar();
            setState(() => savingFile = false);
          }
          return false;
        }
      }
      var previewFailed = false;
      try {
        _file!.previewImage = kIsWeb
            ? kTransparentImage
            : await _currentPagePng();
      } catch (error) {
        // Thumbnail rendering is optional; never block saving document bytes.
        debugPrint('Could not update notebook thumbnail: $error');
        _file!.previewImage ??= kTransparentImage;
        previewFailed = true;
      }
      final savedRevision = _revision;
      final backgrounds = <String, XppBackgroundPdf>{};
      for (final page in _file!.pages ?? <XppPage>[]) {
        final background = page.background;
        if (background is XppBackgroundPdf && background.filename != null) {
          backgrounds.putIfAbsent(background.filename!, () => background);
        }
      }
      if (storage is LocalNotebookStorage &&
          _file!.storage is InternalNotebookStorage &&
          backgrounds.isNotEmpty) {
        final proceed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(S.of(dialogContext).internalPdfExternalTitle),
            content: Text(S.of(dialogContext).internalPdfExternalWarning),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(S.of(dialogContext).cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(S.of(dialogContext).save),
              ),
            ],
          ),
        );
        if (!mounted) return false;
        if (proceed != true) {
          savingSnackBar.close();
          setState(() => savingFile = false);
          return false;
        }
      }
      final bytes = await _file!.toUint8ListAsync();
      if (!mounted) return false;
      if (!kIsWeb &&
          !saveAs &&
          storage is LocalNotebookStorage &&
          filePath != null) {
        final draft = RecoveryDraft(
          id: _draftId,
          bytes: bytes,
          page: currentPage,
          title: _file!.title,
          originalPath: filePath,
          backendId: storage.id,
          cachedOrigin: _file!.openedFromCache,
        );
        final checkpoint = _draftWork.then((_) async {
          if (_draftRevision > savedRevision) return;
          await DraftRecovery.save(draft);
          _hasRecoveryDraft = true;
          _draftRevision = savedRevision;
        });
        _draftWork = checkpoint.catchError((Object _) {});
        await checkpoint;
        if (!mounted) return false;
      }
      if (cacheToken != null)
        unawaited(
          _file!.cacheSnapshot(
            bytes,
            dirty: true,
            page: currentPage,
            expectedGeneration: cacheGeneration,
            cacheToken: cacheToken,
          ),
        );
      final resources = backgrounds.entries
          .map(
            (entry) => NotebookPdfResource(
              reference: entry.key,
              read: () async {
                return (await _file!.readBackgroundPdf(
                  context,
                  entry.value,
                )).bytes;
              },
            ),
          )
          .toList();
      Future<StoredNotebook?> performSave(StoredNotebook? existing) {
        if (storage is NextcloudStorage) {
          return (storage as NextcloudStorage).save(
            bytes: bytes,
            name: _file!.title!,
            existing: existing,
            pdfs: resources,
            destinationFolder: destination ?? const [],
          );
        }
        if (storage is GoogleDriveStorage) {
          return (storage as GoogleDriveStorage).save(
            bytes: bytes,
            name: _file!.title!,
            existing: existing,
            pdfs: resources,
            destinationFolderId: destination == null || destination.isEmpty
                ? null
                : destination.last,
          );
        }
        return storage.save(
          bytes: bytes,
          name: _file!.title!,
          existing: existing,
          pdfs: resources,
        );
      }

      StoredNotebook? saved;
      try {
        final existing = !saveAs && filePath != null
            ? StoredNotebook(
                backendId: storage.id,
                id: filePath!,
                name: _file!.title!,
              )
            : null;
        // Future.timeout does not cancel a provider write. Permitting a retry
        // while the old request continues can overwrite the newer revision.
        // Keep the save exclusive until the provider reports its outcome.
        Timer? slowSaveTimer;
        if (existing != null) {
          slowSaveTimer = Timer(widget.slowSaveWarningDelay, () {
            if (!mounted || !savingFile) return;
            savingSnackBar.close();
            savingSnackBar = scaffoldMessenger.showSnackBar(
              SnackBar(
                content: Text(S.of(context).stillSaving),
                duration: const Duration(days: 999),
              ),
            );
          });
        }
        try {
          saved = await performSave(existing);
        } finally {
          slowSaveTimer?.cancel();
        }
      } catch (conflict) {
        if (_file!.requiresSeparateCopy) rethrow;
        if (conflict is! NextcloudNameConflict &&
            conflict is! GoogleDriveNameConflict &&
            conflict is! InternalNameConflict)
          rethrow;
        final filename = conflict is NextcloudNameConflict
            ? conflict.filename
            : conflict is GoogleDriveNameConflict
            ? conflict.filename
            : (conflict as InternalNameConflict).notebook.name;
        final existingId = conflict is NextcloudNameConflict
            ? conflict.notebookId
            : conflict is GoogleDriveNameConflict
            ? conflict.fileId
            : (conflict as InternalNameConflict).notebook.id;
        if (!mounted) return false;
        if (_file!.openedFromCache) {
          final choice = await confirmCachedOverwrite(context);
          if (!mounted) return false;
          if (choice == CachedSaveChoice.copy) {
            savingSnackBar.close();
            setState(() => savingFile = false);
            return await saveFile(saveAs: true);
          }
          if (choice == CachedSaveChoice.cancel) {
            savingSnackBar.close();
            setState(() => savingFile = false);
            return false;
          }
        }
        final replace = _file!.openedFromCache
            ? true
            : await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(S.of(context).nextcloudReplaceTitle),
                  content: Text(
                    '${S.of(context).nextcloudReplaceMessage}\n$filename',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(S.of(context).cancel),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: Text(S.of(context).nextcloudReplace),
                    ),
                  ],
                ),
              );
        if (replace == true)
          saved = await performSave(
            StoredNotebook(
              backendId: storage.id,
              id: existingId,
              name: _file!.title!,
            ),
          );
      }
      if (saved == null) {
        if (mounted) {
          savingSnackBar.close();
          scaffoldMessenger.removeCurrentSnackBar();
          setState(() {
            savingFile = false;
          });
        }
        return false;
      }
      final savedPath = saved.id;
      _file!.storage = storage;
      _file!.storageNotebook = saved;
      if (destinationNames != null) {
        _file!.recentFolderPath = recentFolderPathFor(
          storage,
          destinationNames!,
        );
        _file!.recentFileName = recentNotebookFileName(_file!.title!);
      } else if (saveAs) {
        _file!.recentFolderPath = null;
        _file!.recentFileName = null;
      }
      _file!.recentFolderPath ??= recentKnownFolderPath(storage, saved);
      _file!.recentFileName ??= recentKnownFileName(storage, saved);
      _file!.captureCloudSourceDigest();
      _file!.requiresSeparateCopy = false;
      filePath = savedPath;
      _file!.openedFromCache = false;
      final savedFile = _file!;
      final savedPage = currentPage;
      final destinationToken =
          cacheToken != null &&
              NotebookCache.instance.isCurrent(saved, cacheToken)
          ? cacheToken
          : (cacheToken == null ||
                    originalNotebook?.backendId != saved.backendId ||
                    originalNotebook?.id != saved.id) &&
                cacheRemovalSerial == NotebookCache.instance.removalSerial &&
                cacheGeneration == NotebookCache.instance.generation
          ? NotebookCache.instance.tokenFor(saved)
          : null;
      if (destinationToken != null)
        unawaited(
          _draftWork.then(
            (_) => savedFile.cacheSnapshot(
              bytes,
              dirty: false,
              page: savedPage,
              saved: _revision == savedRevision,
              expectedGeneration: cacheGeneration,
              cacheToken: destinationToken,
            ),
          ),
        );

      await RecentFiles.remember(
        path: savedPath,
        name: _file!.title!,
        preview: _file!.previewImage,
        modified: DateTime.now(),
        currentPage: currentPage,
        backendId: storage.id,
        pdfReferences: backgrounds.keys.toList(),
        readablePath: _file!.recentFolderPath,
        readableName: _file!.recentFileName,
        providerLabel: recentProviderLabel(storage),
      );

      if (_revision == savedRevision) {
        await _removeDraft();
        if (_revision != savedRevision) _recordDraftActivity();
      }

      if (!mounted) return false;
      savingSnackBar.close();
      scaffoldMessenger.removeCurrentSnackBar();
      setState(() {
        savingFile = false;
        _savedRevision = savedRevision;
      });
      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text(S.of(context).successfullySaved)),
      );
      if (previewFailed) {
        scaffoldMessenger.showSnackBar(
          SnackBar(content: Text(S.of(context).thumbnailSaveWarning)),
        );
      }
      return !_isDirty;
    } catch (error) {
      if (!mounted) return false;
      savingSnackBar.close();
      scaffoldMessenger.removeCurrentSnackBar();
      setState(() => savingFile = false);
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text(
            error is PlatformException &&
                    error.details is Map &&
                    error.details['recoveryAvailable'] == true
                ? S.of(context).safSaveFailed
                : error is NotebookEditConflict
                ? S.of(context).notebookEditConflict
                : S.of(context).unfortunatelyThereWasAnErrorSavingThisFile,
          ),
        ),
      );
      return false;
    }
  }

  @override
  void dispose() {
    _stylusPolicy.dispose();
    WidgetsBinding.instance.removeObserver(this);
    _strokeRasterPolicy.dispose();
    _draftTimer?.cancel();
    _backgroundRenderCommitTimer?.cancel();
    _viewportInteractionIdleTimer?.cancel();
    _deferPdfRasterUpdates.dispose();
    _viewportScale.dispose();
    _canPanViewportListenable.dispose();
    _selectionTranslation.dispose();
    _invalidatePrefetch();
    _navigationGeneration++;
    _pinchGeneration++;
    _zoomAnimationController.dispose();
    _pagesScrollController.dispose();
    _pagesHorizontalScrollController.dispose();
    super.dispose();
  }

  Color getColor(EditingTool? tool) {
    if (tool == EditingTool.HIGHLIGHT) {
      return highlighterColor;
    }
    if (tool == EditingTool.LASER) {
      return _laserColor;
    }
    return toolColor;
  }

  double getWidth(EditingTool? tool) {
    // average pressure is 0.5, so divide by 2
    // see L266
    if (tool == EditingTool.ERASER) {
      return eraserWidth / 2;
    }
    if (tool == EditingTool.HIGHLIGHT) {
      return highlighterWidth;
    }
    return toolWidth / 2;
  }

  double getMinWidth(EditingTool? tool) {
    if (tool == EditingTool.ERASER) {
      return _eraserMinWidth;
    }
    if (tool == EditingTool.HIGHLIGHT) {
      return _highlighterMinWidth;
    }
    return _penMinWidth;
  }

  double getMaxWidth(EditingTool? tool) {
    if (tool == EditingTool.ERASER) {
      return _eraserMaxWidth;
    }
    if (tool == EditingTool.HIGHLIGHT) {
      return _highlighterMaxWidth;
    }
    return _penMaxWidth;
  }

  int getWidthDivisions(EditingTool? tool) {
    if (tool == EditingTool.ERASER) {
      return _eraserWidthDivisions;
    }
    if (tool == EditingTool.HIGHLIGHT) {
      return _highlighterWidthDivisions;
    }
    return _penWidthDivisions;
  }

  void rememberToolSettings() {
    SharedPreferences.getInstance().then((prefs) {
      prefs.setInt(PreferencesKeys.kToolColor, toolColor.toARGB32());
      prefs.setInt(
        PreferencesKeys.kHighlighterColor,
        highlighterColor.toARGB32(),
      );
      prefs.setDouble(PreferencesKeys.kToolWidth, toolWidth);
      prefs.setDouble(PreferencesKeys.kHighlighterWidth, highlighterWidth);
      prefs.setDouble(PreferencesKeys.kEraserWidth, eraserWidth);
    });
  }

  void loadToolSettings() {
    SharedPreferences.getInstance().then((prefs) {
      if (!mounted) return;
      setState(() {
        _annotationMarginsEnabled =
            prefs.getBool(PreferencesKeys.kAnnotationMargins) ?? true;
        toolColor = Color(
          prefs.getInt(PreferencesKeys.kToolColor) ?? _defaultToolColor,
        );
        highlighterColor = Color(
          prefs.getInt(PreferencesKeys.kHighlighterColor) ??
              _defaultHighlighterColor,
        );
        toolWidth = prefs.getDouble(PreferencesKeys.kToolWidth) ?? toolWidth;
        highlighterWidth =
            prefs.getDouble(PreferencesKeys.kHighlighterWidth) ??
            highlighterWidth;
        eraserWidth =
            prefs.getDouble(PreferencesKeys.kEraserWidth) ?? eraserWidth;
        drawWithStylusOnly =
            prefs.getBool(PreferencesKeys.kDrawWithStylusOnly) ??
            drawWithStylusOnly;
        simplifyStrokes =
            prefs.getBool(PreferencesKeys.kSimplifyStrokes) ?? true;
        stylusPressureSensitivity =
            prefs.getBool(PreferencesKeys.kStylusPressureSensitivity) ?? true;
      });
      _scheduleInputModeRefresh();
    });
  }
}

class _UndoEntry {
  final List<_LayerOperation> operations;
  final VoidCallback? customUndo;
  final XppPage page;

  _UndoEntry(this.operations) : customUndo = null, page = operations.first.page;

  _UndoEntry.custom(this.page, VoidCallback undo)
    : operations = const [],
      customUndo = undo;
}

enum _UnsavedChangesAction { save, discard, cancel }

enum _PdfBackgroundPlacement { insert, replace }

class _TopScrollPosition {
  const _TopScrollPosition({required this.pageIndex, required this.pageY});

  final int pageIndex;
  final double pageY;
}

class _ViewportPinchMetrics {
  const _ViewportPinchMetrics({
    required this.focalPoint,
    required this.distance,
  });

  final Offset focalPoint;
  final double distance;
}

class _SelectionMoveOriginal {
  final XppPage page;
  final XppLayer layer;
  final XppContent content;
  final int index;

  _SelectionMoveOriginal({
    required this.page,
    required this.layer,
    required this.content,
    required this.index,
  });
}

enum _LayerOperationType { added, removed }

class _LayerOperation {
  final XppPage page;
  final XppLayer layer;
  final XppContent content;
  final int index;
  final _LayerOperationType type;

  _LayerOperation._({
    required this.page,
    required this.layer,
    required this.content,
    required this.index,
    required this.type,
  });

  factory _LayerOperation.added({
    required XppPage page,
    required XppLayer layer,
    required XppContent content,
    required int index,
  }) {
    return _LayerOperation._(
      page: page,
      layer: layer,
      content: content,
      index: index,
      type: _LayerOperationType.added,
    );
  }

  factory _LayerOperation.removed({
    required XppPage page,
    required XppLayer layer,
    required XppContent content,
    required int index,
  }) {
    return _LayerOperation._(
      page: page,
      layer: layer,
      content: content,
      index: index,
      type: _LayerOperationType.removed,
    );
  }

  void undo() {
    switch (type) {
      case _LayerOperationType.added:
        _removeContent();
        break;
      case _LayerOperationType.removed:
        _restoreContent();
        break;
    }
  }

  void _removeContent() {
    final contentList = List<XppContent?>.from(layer.content ?? []);
    final contentIndex = contentList.indexWhere(
      (item) => identical(item, content),
    );
    if (contentIndex == -1) return;

    contentList.removeAt(contentIndex);
    layer.content = contentList;
  }

  void _restoreContent() {
    final contentList = List<XppContent?>.from(layer.content ?? []);
    if (contentList.any((item) => identical(item, content))) return;

    contentList.insert(index.clamp(0, contentList.length), content);
    layer.content = contentList;
  }
}

class _PinchAnchor {
  final XppPage page;
  final Offset fraction;

  const _PinchAnchor({required this.page, required this.fraction});
}

class _EraserContentIndex {
  static const double _cellSize = 96;

  final Map<_EraserIndexCell, Set<XppContent>> _cellContent = {};
  final Map<XppContent, Set<_EraserIndexCell>> _contentCells = {};

  _EraserContentIndex.fromContent(Iterable<XppContent?>? content) {
    if (content == null) return;
    for (final item in content) {
      add(item);
    }
  }

  void add(XppContent? content) {
    final bounds = content?.eraseBounds;
    if (content == null || bounds == null || bounds.isEmpty) return;

    final cells = _cellsForRect(bounds);
    _contentCells[content] = cells;
    for (final cell in cells) {
      (_cellContent[cell] ??= <XppContent>{}).add(content);
    }
  }

  void remove(XppContent content) {
    final cells = _contentCells.remove(content);
    if (cells == null) return;

    for (final cell in cells) {
      final contentForCell = _cellContent[cell];
      if (contentForCell == null) continue;
      contentForCell.remove(content);
      if (contentForCell.isEmpty) _cellContent.remove(cell);
    }
  }

  Set<XppContent> query(Rect rect) {
    final candidates = <XppContent>{};
    final hitSlop = rect.width / 2;
    for (final cell in _cellsForRect(rect)) {
      final contentForCell = _cellContent[cell];
      if (contentForCell == null) continue;
      for (final content in contentForCell) {
        final bounds = content.eraseBounds;
        if (bounds != null && bounds.inflate(hitSlop).contains(rect.center)) {
          candidates.add(content);
        }
      }
    }
    return candidates;
  }

  Set<_EraserIndexCell> _cellsForRect(Rect rect) {
    final left = (rect.left / _cellSize).floor();
    final right = (rect.right / _cellSize).floor();
    final top = (rect.top / _cellSize).floor();
    final bottom = (rect.bottom / _cellSize).floor();
    final cells = <_EraserIndexCell>{};

    for (var x = left; x <= right; x++) {
      for (var y = top; y <= bottom; y++) {
        cells.add(_EraserIndexCell(x, y));
      }
    }
    return cells;
  }
}

class _EraserIndexCell {
  final int x;
  final int y;

  const _EraserIndexCell(this.x, this.y);

  @override
  bool operator ==(Object other) {
    return other is _EraserIndexCell && other.x == x && other.y == y;
  }

  @override
  int get hashCode => Object.hash(x, y);
}
