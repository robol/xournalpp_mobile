import 'package:material_ui/material_ui.dart';
import 'package:xournalpp/generated/l10n.dart';
import 'package:xournalpp/src/GoogleDriveStorage.dart';
import 'package:xournalpp/src/NextcloudStorage.dart';
import 'package:xournalpp/src/NotebookStorage.dart';

class CloudSaveFolderDialog extends StatefulWidget {
  const CloudSaveFolderDialog({
    super.key,
    required this.storage,
    this.onFolderNames,
  });
  final NotebookStorage storage;
  final ValueChanged<List<String>>? onFolderNames;
  @override
  State<CloudSaveFolderDialog> createState() => _CloudSaveFolderDialogState();
}

class _CloudSaveFolderDialogState extends State<CloudSaveFolderDialog> {
  final List<({String id, String name})> path = [];
  late Future<List<({String id, String name})>> listing;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final storage = widget.storage;
    if (storage is NextcloudStorage) {
      listing = storage
          .listFolder(path.map((item) => item.id).toList())
          .then(
            (result) =>
                result.folders.map((name) => (id: name, name: name)).toList(),
          );
    } else {
      final drive = storage as GoogleDriveStorage;
      listing = drive
          .listFolder(path.isEmpty ? drive.folderId : path.last.id)
          .then(
            (result) => result.folders
                .map((item) => (id: item.id, name: item.name))
                .toList(),
          );
    }
  }

  void _navigate(
    Future<List<({String id, String name})>> currentListing,
    void Function() changePath,
  ) {
    // A second tap can arrive before the first navigation has rebuilt the UI.
    if (listing != currentListing) return;
    setState(() {
      changePath();
      _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentListing = listing;
    return FutureBuilder<List<({String id, String name})>>(
      future: currentListing,
      builder: (context, snapshot) {
        // FutureBuilder retains the previous folder's data while waiting.
        final loading = snapshot.connectionState != ConnectionState.done;
        final canChoose = !loading && snapshot.hasData && !snapshot.hasError;
        return AlertDialog(
          title: Text(S.of(context).nextcloudChooseFolder),
          content: SizedBox(
            width: 450,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('/${path.map((item) => item.name).join('/')}'),
                Flexible(
                  child: loading
                      ? const Center(child: CircularProgressIndicator())
                      : ListView(
                          shrinkWrap: true,
                          children: [
                            if (path.isNotEmpty)
                              ListTile(
                                leading: const Icon(Icons.arrow_upward),
                                title: Text(
                                  S.of(context).nextcloudParentFolder,
                                ),
                                onTap: () => _navigate(
                                  currentListing,
                                  () => path.removeLast(),
                                ),
                              ),
                            if (snapshot.hasError)
                              Text(
                                '${S.of(context).errorOpeningFile}${snapshot.error}',
                              )
                            else if (snapshot.hasData)
                              for (final folder in snapshot.data!)
                                ListTile(
                                  leading: const Icon(Icons.folder),
                                  title: Text(folder.name),
                                  onTap: () => _navigate(
                                    currentListing,
                                    () => path.add(folder),
                                  ),
                                ),
                          ],
                        ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(S.of(context).cancel),
            ),
            TextButton(
              onPressed: canChoose
                  ? () {
                      if (listing != currentListing) return;
                      widget.onFolderNames?.call(
                        path.map((item) => item.name).toList(),
                      );
                      Navigator.pop(
                        context,
                        path.map((item) => item.id).toList(),
                      );
                    }
                  : null,
              child: Text(S.of(context).nextcloudUseFolder),
            ),
          ],
        );
      },
    );
  }
}
