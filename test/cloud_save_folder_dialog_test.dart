import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:xournalpp/generated/l10n.dart';
import 'package:xournalpp/src/NextcloudConnection.dart';
import 'package:xournalpp/src/NextcloudStorage.dart';
import 'package:xournalpp/widgets/CloudSaveFolderDialog.dart';

class _ControlledNextcloudStorage extends NextcloudStorage {
  _ControlledNextcloudStorage(MockClient client)
    : super(
        NextcloudCredentials(
          server: NextcloudConnection.serverUri('https://example.test/cloud'),
          username: 'alice',
          password: 'secret',
        ),
        [],
        client: client,
      );

  final requests = <List<String>>[];
  final responses = <Completer<NextcloudFolderListing>>[];

  @override
  Future<NextcloudFolderListing> listFolder(List<String> folder) {
    requests.add(List.of(folder));
    final response = Completer<NextcloudFolderListing>();
    responses.add(response);
    return response.future;
  }

  void completeListing(List<String> folders) {
    responses.last.complete(
      NextcloudFolderListing(folders: folders, notebooks: []),
    );
  }
}

void main() {
  testWidgets(
    'cloud save navigation ignores stale taps and waits for listing',
    (tester) async {
      final client = MockClient((_) async {
        throw StateError('Unexpected HTTP request');
      });
      addTearDown(client.close);
      final storage = _ControlledNextcloudStorage(client);
      List<String>? chosenIds;
      List<String>? chosenNames;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.delegate.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  chosenIds = await showDialog<List<String>>(
                    context: context,
                    builder: (_) => CloudSaveFolderDialog(
                      storage: storage,
                      onFolderNames: (names) => chosenNames = names,
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      TextButton chooseButton() => tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'Use this folder'),
      );

      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(storage.requests, [<String>[]]);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(chooseButton().onPressed, isNull);

      storage.completeListing(['Courses', 'Other']);
      await tester.pumpAndSettle();
      final staleTap = tester
          .widget<ListTile>(find.widgetWithText(ListTile, 'Other'))
          .onTap!;
      final staleConfirm = chooseButton().onPressed!;

      await tester.tap(find.text('Courses'));
      // Simulate events delivered before the rebuild removes the old controls.
      staleTap();
      staleConfirm();
      await tester.pump();
      expect(storage.requests, [
        <String>[],
        ['Courses'],
      ]);
      expect(chosenIds, isNull);
      expect(chosenNames, isNull);
      expect(find.text('/Courses'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Other'), findsNothing);
      expect(find.text('Parent folder'), findsNothing);
      expect(chooseButton().onPressed, isNull);

      storage.responses.last.completeError(StateError('Server unavailable'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Server unavailable'), findsOneWidget);
      expect(chooseButton().onPressed, isNull);

      final staleParent = tester
          .widget<ListTile>(find.widgetWithText(ListTile, 'Parent folder'))
          .onTap!;
      await tester.tap(find.text('Parent folder'));
      staleParent();
      await tester.pump();
      expect(storage.requests, [
        <String>[],
        ['Courses'],
        <String>[],
      ]);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.textContaining('Server unavailable'), findsNothing);
      expect(chooseButton().onPressed, isNull);

      storage.completeListing(['Courses', 'Other']);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Courses'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      storage.completeListing(['Week 1']);
      await tester.pumpAndSettle();
      expect(find.text('Week 1'), findsOneWidget);
      expect(find.text('Other'), findsNothing);
      expect(chooseButton().onPressed, isNotNull);
      await tester.tap(find.text('Use this folder'));
      await tester.pumpAndSettle();
      expect(chosenIds, ['Courses']);
      expect(chosenNames, ['Courses']);
    },
  );
}
