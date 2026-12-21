import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xournalpp/generated/l10n.dart';
import 'package:xournalpp/pages/SettingsPage.dart';
import 'package:xournalpp/pages/GoogleDriveSettingsPage.dart';
import 'package:xournalpp/src/GoogleDriveManager.dart';
import 'package:xournalpp/src/globals.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
  });

  test('Drive availability respects the feature flag and platform', () {
    for (final platform in TargetPlatform.values) {
      debugDefaultTargetPlatformOverride = platform;
      final supported =
          !kIsWeb &&
          (platform == TargetPlatform.android ||
              platform == TargetPlatform.linux ||
              platform == TargetPlatform.windows);
      expect(GoogleDriveManager.supported, supported, reason: '$platform');
      expect(
        GoogleDriveManager.available,
        googleDriveEnabled && supported,
        reason: '$platform',
      );
    }
  });

  test(
    'unavailable Drive cannot authenticate or restore configuration',
    () async {
      // Exercise the unavailable path even when Drive is enabled.
      debugDefaultTargetPlatformOverride = googleDriveEnabled
          ? TargetPlatform.iOS
          : TargetPlatform.android;
      SharedPreferences.setMockInitialValues({
        'googleDrive.folder.v1': '{"accountId":"existing","folderId":"root"}',
      });

      expect(GoogleDriveManager.available, isFalse);
      await expectLater(GoogleDriveManager.connect(), throwsUnsupportedError);
      expect(
        () => GoogleDriveManager.forFolder('root'),
        throwsUnsupportedError,
      );
      await GoogleDriveManager.restore();
      expect(GoogleDriveManager.current, isNull);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey('googleDrive.folder.v1'), isTrue);
    },
  );

  test(
    'Drive does not restore an account without saved configuration',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      SharedPreferences.setMockInitialValues({});

      await GoogleDriveManager.restore();
      expect(GoogleDriveManager.current, isNull);
      expect(
        () => GoogleDriveManager.forFolder('root'),
        GoogleDriveManager.available ? throwsStateError : throwsUnsupportedError,
      );
    },
  );

  testWidgets(
    'Drive settings follow the feature flag',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.delegate.supportedLocales,
          home: const SettingsPage(),
        ),
      );
      await tester.pumpAndSettle();
      final tile = find.widgetWithText(ListTile, 'Google Drive');
      expect(tile, findsOneWidget);
      expect(tester.widget<ListTile>(tile).enabled, googleDriveEnabled);
      expect(
        find.text('Unavailable pending Google API approval'),
        GoogleDriveManager.available ? findsNothing : findsOneWidget,
      );

      if (GoogleDriveManager.available) {
        expect(tester.widget<ListTile>(tile).onTap, isNotNull);
        await tester.ensureVisible(tile);
        await tester.tap(tile);
        await tester.pumpAndSettle();
        expect(find.byType(GoogleDriveSettingsPage), findsOneWidget);
        expect(
          find.widgetWithText(FilledButton, 'Connect Google Drive'),
          findsOneWidget,
        );
      } else {
        expect(tester.widget<ListTile>(tile).onTap, isNull);
        await tester.tap(tile);
        await tester.pumpAndSettle();
        expect(find.byType(GoogleDriveSettingsPage), findsNothing);
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}
