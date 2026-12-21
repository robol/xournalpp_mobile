import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xournalpp/main.dart';
import 'package:xournalpp/layer_contents/XppText.dart';
import 'package:xournalpp/src/AppearanceController.dart';
import 'package:xournalpp/src/globals.dart';
import 'package:xournalpp/pages/CanvasPage.dart';
import 'package:xournalpp/pages/OpenPage.dart';
import 'package:xournalpp/pages/SettingsPage.dart';
import 'package:xournalpp/src/XppFile.dart';
import 'package:xournalpp/widgets/ToolSettingDialog.dart';
import 'package:xournalpp/widgets/XppPageStack.dart';

void main() {
  for (final mode in [ThemeMode.dark, ThemeMode.light]) {
    for (final platformBrightness in Brightness.values) {
      testWidgets(
        '$mode routes share workspace colors with $platformBrightness OS',
        (tester) async {
          SharedPreferences.setMockInitialValues({
            if (mode == ThemeMode.light)
              PreferencesKeys.kAppearanceTheme: 'light',
          });
          tester.platformDispatcher.platformBrightnessTestValue =
              platformBrightness;
          addTearDown(
            tester.platformDispatcher.clearPlatformBrightnessTestValue,
          );
          await tester.pumpWidget(XournalppMobile());
          await tester.pumpAndSettle();
          final homeContext = tester.element(find.byType(OpenPage));
          final homeTheme = Theme.of(homeContext);
          expect(
            homeTheme.brightness,
            mode == ThemeMode.light ? Brightness.light : Brightness.dark,
          );
          expect(
            homeTheme.scaffoldBackgroundColor,
            mode == ThemeMode.light
                ? const Color(0xfff6f8fa)
                : const Color(0xff263238),
          );

          void checkRouteTheme(Finder route) {
            final theme = Theme.of(tester.element(route));
            expect(theme.colorScheme, homeTheme.colorScheme);
            expect(
              theme.appBarTheme.backgroundColor,
              homeTheme.colorScheme.surface,
            );
            expect(
              theme.appBarTheme.foregroundColor,
              homeTheme.colorScheme.onSurface,
            );
            expect(
              theme.textTheme.titleLarge!.color,
              homeTheme.colorScheme.onSurface,
            );
            final appBar = tester.widget<AppBar>(find.byType(AppBar));
            expect(
              appBar.backgroundColor ?? theme.appBarTheme.backgroundColor,
              homeTheme.colorScheme.surface,
            );
          }

          final navigator = Navigator.of(homeContext);
          navigator.push(
            MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
          );
          await tester.pumpAndSettle();
          checkRouteTheme(find.byType(SettingsPage));
          await tester.scrollUntilVisible(
            find.widgetWithText(SwitchListTile, 'Simplify strokes'),
            200,
          );
          expect(
            find.widgetWithText(SwitchListTile, 'Simplify strokes'),
            findsOneWidget,
          );
          navigator.pop();
          await tester.pumpAndSettle();
          navigator.push(
            MaterialPageRoute<void>(
              builder: (_) => CanvasPage(file: XppFile.empty()),
            ),
          );
          await tester.pumpAndSettle();
          checkRouteTheme(find.byType(CanvasPage));
          final paper = find.descendant(
            of: find.byType(XppPageStack),
            matching: find.byWidgetPredicate(
              (widget) => widget is ColoredBox && widget.color == Colors.white,
            ),
          );
          expect(paper, findsWidgets);

          final canvasContext = tester.element(find.byType(CanvasPage));
          showDialog<void>(
            context: canvasContext,
            builder: (_) => ToolSettingDialog(width: 1, color: Colors.black),
          );
          await tester.pumpAndSettle();
          final dialogContext = tester.element(find.byType(ToolSettingDialog));
          expect(Theme.of(dialogContext).colorScheme, homeTheme.colorScheme);
          expect(
            find.byWidgetPredicate(
              (widget) =>
                  widget is Container &&
                  widget.decoration is BoxDecoration &&
                  (widget.decoration! as BoxDecoration).color ==
                      homeTheme.colorScheme.surfaceContainerHigh,
            ),
            findsWidgets,
          );
          await tester.tap(
            find.descendant(
              of: find.byType(ToolSettingDialog),
              matching: find.byTooltip('Color'),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.byType(MaterialPicker), findsOneWidget);
          expect(
            find.descendant(
              of: find.byType(MaterialPicker),
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is Container &&
                    widget.decoration is BoxDecoration &&
                    (widget.decoration! as BoxDecoration).color ==
                        homeTheme.cardColor,
              ),
            ),
            findsWidgets,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('appearance changes immediately and preserves the open editor', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    final file = XppFile.empty(title: 'Appearance test');
    final layer = file.pages!.first.layers!.last;
    final original = XppText(
      text: 'Original',
      offset: const Offset(10, 10),
      size: 12,
    );
    layer.content!.add(original);

    await tester.pumpWidget(const XournalppMobile());
    await tester.pumpAndSettle();
    final navigator = Navigator.of(tester.element(find.byType(OpenPage)));
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => CanvasPage(file: file)),
    );
    await tester.pumpAndSettle();
    final dynamic canvas = tester.state(find.byType(CanvasPage));

    final initialScale = canvas.pageScale as double;
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zoom in'));
    await tester.pumpAndSettle();
    final scale = canvas.pageScale as double;
    expect(scale, greaterThan(initialScale));
    final page = canvas.currentPage;

    final edited = XppText(
      text: 'Unsaved edit',
      offset: const Offset(10, 10),
      size: 12,
    );
    tester.widget<XppPageStack>(find.byType(XppPageStack)).onReplaceContent!(
      layer,
      original,
      edited,
    );
    await tester.pumpAndSettle();
    final xml = file.pages!.first.toXmlElement().toXmlString();

    navigator.push(
      MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
    final selector = find.byKey(const ValueKey('appearanceThemeSelector'));
    expect(
      tester.widget<DropdownButton<ThemeMode>>(selector).value,
      ThemeMode.dark,
    );
    await tester.tap(selector);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Light').last);
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(SettingsPage))).brightness,
      Brightness.light,
    );
    expect(
      tester.widget<DropdownButton<ThemeMode>>(selector).value,
      ThemeMode.light,
    );
    expect(
      (await SharedPreferences.getInstance()).getString(
        PreferencesKeys.kAppearanceTheme,
      ),
      'light',
    );

    navigator.pop();
    await tester.pumpAndSettle();
    expect(tester.state(find.byType(CanvasPage)), same(canvas));
    expect(
      Theme.of(tester.element(find.byType(CanvasPage))).brightness,
      Brightness.light,
    );
    expect(canvas.currentPage, page);
    expect(canvas.pageScale, scale);
    expect(file.pages!.first.toXmlElement().toXmlString(), xml);
    expect(layer.content!.single, same(edited));
    await tester.tap(find.byTooltip('Undo last operation'));
    await tester.pumpAndSettle();
    expect(layer.content!.single, same(original));

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await tester.pumpWidget(const XournalppMobile());
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(OpenPage))).brightness,
      Brightness.light,
    );
  });

  testWidgets(
    'system mode follows platform brightness, explicit dark does not',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        PreferencesKeys.kAppearanceTheme: 'system',
      });
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await tester.pumpWidget(const XournalppMobile());
      await tester.pumpAndSettle();
      Brightness brightness() =>
          Theme.of(tester.element(find.byType(OpenPage))).brightness;
      expect(brightness(), Brightness.light);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();
      expect(brightness(), Brightness.dark);
      final controller = AppearanceScope.maybeOf(
        tester.element(find.byType(OpenPage)),
      )!;
      await controller.setMode(ThemeMode.dark);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      await tester.pumpAndSettle();
      expect(brightness(), Brightness.dark);
    },
  );

  test('appearance preference falls back to dark and rapid changes persist in order', () async {
    SharedPreferences.setMockInitialValues({
      PreferencesKeys.kAppearanceTheme: 'unknown',
    });
    expect(await AppearanceController.readPreference(), ThemeMode.dark);
    final controller = AppearanceController();
    addTearDown(controller.dispose);
    final first = controller.setMode(ThemeMode.light);
    final second = controller.setMode(ThemeMode.system);
    final third = controller.setMode(ThemeMode.dark);
    expect(controller.mode, ThemeMode.dark);
    await Future.wait([first, second, third]);
    expect(await AppearanceController.readPreference(), ThemeMode.dark);
  });

  test('swatch icons contrast with ink colors in either workspace', () {
    for (final theme in [kAppTheme, kLightAppTheme]) {
      final background = theme.colorScheme.surfaceContainer;
      expect(swatchForeground(Colors.black, background), Colors.white);
      expect(swatchForeground(Colors.white, background), Colors.black);
      expect(swatchForeground(Colors.yellow, background), Colors.black);
      for (final swatch in [
        Colors.black,
        Colors.white,
        Colors.yellow,
        Colors.blue,
        Colors.black.withValues(alpha: .3),
      ]) {
        final visible = Color.alphaBlend(swatch, background).computeLuminance();
        final icon = swatchForeground(swatch, background).computeLuminance();
        final ratio = visible > icon
            ? (visible + .05) / (icon + .05)
            : (icon + .05) / (visible + .05);
        expect(ratio, greaterThanOrEqualTo(4.5));
      }
    }
  });
}
