import 'package:flutter/foundation.dart' show ChangeNotifier, debugPrint;
import 'package:material_ui/material_ui.dart'
    show BuildContext, InheritedNotifier, ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xournalpp/src/globals.dart';

/// App-wide appearance preference, independent of notebook state.
class AppearanceController extends ChangeNotifier {
  AppearanceController({ThemeMode initialMode = ThemeMode.dark})
    : _mode = initialMode;

  ThemeMode _mode;
  ThemeMode get mode => _mode;
  int _revision = 0;
  bool _disposed = false;
  Future<void> _pendingWrite = Future<void>.value();

  static Future<ThemeMode> readPreference() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return switch (preferences.getString(PreferencesKeys.kAppearanceTheme)) {
        'light' => ThemeMode.light,
        'system' => ThemeMode.system,
        _ => ThemeMode.dark,
      };
    } catch (error) {
      debugPrint('Could not read appearance preference: $error');
      return ThemeMode.dark;
    }
  }

  /// A delayed read must not undo a choice made while the app was starting.
  Future<void> restore() async {
    final revision = _revision;
    final restored = await readPreference();
    if (_disposed || revision != _revision || restored == _mode) return;
    _mode = restored;
    notifyListeners();
  }

  /// Apply immediately and serialize preference writes so rapid toggles
  /// cannot leave an older selection persisted on disk.
  Future<void> setMode(ThemeMode mode) {
    if (_disposed) return Future<void>.value();
    _revision++;
    if (_mode != mode) {
      _mode = mode;
      notifyListeners();
    }
    Future<void> write() async {
      final preferences = await SharedPreferences.getInstance();
      if (!await preferences.setString(
        PreferencesKeys.kAppearanceTheme,
        mode.name,
      )) {
        throw StateError('Could not save appearance preference');
      }
    }

    final operation = _pendingWrite.then(
      (_) => write(),
      onError: (Object _) => write(),
    );
    _pendingWrite = operation;
    return operation;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// Access the shared controller from pushed routes, without a global singleton.
class AppearanceScope extends InheritedNotifier<AppearanceController> {
  const AppearanceScope({
    super.key,
    required AppearanceController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppearanceController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppearanceScope>()?.notifier;
}
