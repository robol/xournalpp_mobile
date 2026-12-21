import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/foundation.dart';
// Required only to preserve the legacy color picker's theme until it migrates.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy show Theme;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:pdfrx/pdfrx.dart';
import 'package:xournalpp/pages/OpenPage.dart';
import 'package:xournalpp/src/AppTheme.dart';
import 'package:xournalpp/src/AppearanceController.dart';

import 'generated/l10n.dart';

export 'package:xournalpp/src/AppTheme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await pdfrxFlutterInitialize();

  /*
  /// STEP 1. Create catcher configuration.
  /// Debug configuration with dialog report mode and console handler. It will show dialog and once user accepts it, error will be shown   /// in console.
  CatcherOptions debugOptions = CatcherOptions(DialogReportMode(), [
    ConsoleHandler(),
  ]);

  /// Release configuration. Same as above, but once user accepts dialog, user will be prompted to send email with crash to support.
  CatcherOptions releaseOptions = CatcherOptions(DialogReportMode(), [
    EmailManualHandler(["leo@robol.it"])
  ]);

  /// STEP 2. Pass your root widget (MyApp) along with Catcher configuration:
  Catcher(XournalppMobile(),
      debugConfig: debugOptions, releaseConfig: releaseOptions);*/
  runApp(
    XournalppMobile(
      initialThemeMode: await AppearanceController.readPreference(),
    ),
  );
}

class XournalppMobile extends StatefulWidget {
  const XournalppMobile({super.key, this.initialThemeMode});

  final ThemeMode? initialThemeMode;

  @override
  State<XournalppMobile> createState() => _XournalppMobileState();
}

class _XournalppMobileState extends State<XournalppMobile> {
  static const _intentChannel = MethodChannel('it.robol.xournal.mobile/intent');
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final AppearanceController _appearance;
  final _home = OpenPage();
  bool _drainingIntents = false;
  bool _intentNotificationPending = false;

  @override
  void initState() {
    super.initState();
    _appearance = AppearanceController(
      initialMode: widget.initialThemeMode ?? ThemeMode.dark,
    );
    if (widget.initialThemeMode == null) unawaited(_appearance.restore());
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      _intentChannel.setMethodCallHandler((call) async {
        if (call.method == 'openIntentsAvailable') _drainIntents();
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => _drainIntents());
    }
  }

  Future<void> _drainIntents() async {
    if (!mounted) return;
    if (_drainingIntents) {
      _intentNotificationPending = true;
      return;
    }
    _drainingIntents = true;
    try {
      do {
        _intentNotificationPending = false;
        final intents = await _intentChannel.invokeListMethod<dynamic>(
          'takeOpenIntents',
        );
        for (final intent in intents ?? const []) {
          if (!mounted) return;
          await _navigatorKey.currentState?.push(
            MaterialPageRoute<void>(
              builder: (_) => OpenPage(initialExternalIntent: intent),
            ),
          );
        }
      } while (mounted && _intentNotificationPending);
    } on MissingPluginException {
      // The native channel is unavailable in widget tests and non-Android hosts.
    } finally {
      _drainingIntents = false;
    }
  }

  @override
  void dispose() {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      _intentChannel.setMethodCallHandler(null);
    }
    _appearance.dispose();
    super.dispose();
  }

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return AppearanceScope(
      controller: _appearance,
      child: ListenableBuilder(
        listenable: _appearance,
        builder: (context, _) => MaterialApp(
          navigatorKey: _navigatorKey,
          // Some third-party widgets still read the legacy Flutter design theme.
          // The upstream utility is intentionally temporary until the picker migrates.
          // ignore: deprecated_member_use
          builder: (context, child) => MaterialUiCompatibilityBridge(
            child: Builder(
              builder: (context) => legacy.Theme(
                data: legacy.Theme.of(context)
                    .copyWith(cardColor: Theme.of(context).cardColor),
                child: child ?? const SizedBox.shrink(),
              ),
            ),
          ),
          debugShowCheckedModeBanner: false,
          title: kIsWeb ? 'Xournal++ Web' : 'Xournal++ Mobile',
          localizationsDelegates: [
            S.delegate,
            DefaultMaterialLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.delegate.supportedLocales,
          themeMode: _appearance.mode,
          theme: kLightAppTheme,
          darkTheme: kAppTheme,
          home: _home,
        ),
      ),
    );
  }
}
