import 'package:xournalpp/widgets/NotebookCacheSettings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:xournalpp/src/NextcloudManager.dart';
import 'package:xournalpp/src/GoogleDriveManager.dart';
import 'package:xournalpp/pages/GoogleDriveSettingsPage.dart';
import 'package:xournalpp/pages/NextcloudSettingsPage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xournalpp/generated/l10n.dart';
import 'package:xournalpp/src/globals.dart';
import 'package:xournalpp/src/AppearanceController.dart';
import 'package:xournalpp/widgets/MainDrawer.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _annotationMargins = true;
  bool _drawWithStylusOnly = false;
  bool _simplifyStrokes = true;
  bool _stylusPressureSensitivity = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  Widget build(BuildContext context) {
    final appearance = AppearanceScope.maybeOf(context);
    return Scaffold(
      drawer: MainDrawer(),
      appBar: AppBar(title: Text(S.of(context).settingsTitle)),
      body: ListView(
        children: [
          if (appearance != null) ...[
            _sectionTitle(context, S.of(context).settingsAppearanceSection),
            _themeSelector(context, appearance),
          ],
          if (!kIsWeb || GoogleDriveManager.supported)
            _sectionTitle(context, S.of(context).settingsCloudSection),
          if (GoogleDriveManager.supported)
            ValueListenableBuilder<int>(
              valueListenable: GoogleDriveManager.changes,
              builder: (context, _, __) => ListTile(
                enabled: GoogleDriveManager.available,
                leading: const Icon(Icons.add_to_drive),
                title: const Text('Google Drive'),
                subtitle: Text(
                  !googleDriveEnabled
                      ? S.of(context).googleDrivePendingApproval
                      : GoogleDriveManager.current == null
                      ? S.of(context).nextcloudNotConnected
                      : S.of(context).googleDriveConnected,
                ),
                onTap: !GoogleDriveManager.available
                    ? null
                    : () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const GoogleDriveSettingsPage(),
                        ),
                      ),
                trailing:
                    !GoogleDriveManager.available ||
                        GoogleDriveManager.current == null
                    ? null
                    : IconButton(
                        tooltip: S.of(context).nextcloudDisconnect,
                        icon: const Icon(Icons.link_off),
                        onPressed: () async {
                          try {
                            await GoogleDriveManager.disconnect();
                          } catch (error) {
                            if (context.mounted)
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(error.toString())),
                              );
                          }
                        },
                      ),
              ),
            ),
          if (!kIsWeb)
            ValueListenableBuilder<int>(
              valueListenable: NextcloudManager.changes,
              builder: (context, _, __) => ListTile(
                leading: const Icon(Icons.cloud_outlined),
                title: const Text('Nextcloud'),
                subtitle: Text(
                  NextcloudManager.current == null
                      ? S.of(context).nextcloudNotConnected
                      : '${NextcloudManager.current!.credentials.server}:${NextcloudManager.current!.folder.join('/')}',
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NextcloudSettingsPage(),
                  ),
                ),
                trailing: NextcloudManager.current == null
                    ? null
                    : IconButton(
                        tooltip: S.of(context).nextcloudDisconnect,
                        icon: const Icon(Icons.link_off),
                        onPressed: () async {
                          try {
                            await NextcloudManager.disconnect();
                          } catch (error) {
                            if (context.mounted)
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(error.toString())),
                              );
                          }
                        },
                      ),
              ),
            ),
          _sectionTitle(context, S.of(context).settingsDrawingSection),
          SwitchListTile(
            title: Text(
              S.of(context).drawStylusOnly,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              S.of(context).fingerPanHint,
              style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 14),
            ),
            value: _drawWithStylusOnly,
            onChanged: _setDrawWithStylusOnly,
          ),
          SwitchListTile(
            title: Text(
              S.of(context).stylusPressureSensitivity,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              S.of(context).stylusPressureSensitivityDescription,
              style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 14),
            ),
            value: _stylusPressureSensitivity,
            onChanged: _setStylusPressureSensitivity,
          ),
          SwitchListTile(
            title: Text(
              S.of(context).simplifyStrokes,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              S.of(context).simplifyStrokesDescription,
              style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 14),
            ),
            value: _simplifyStrokes,
            onChanged: _setSimplifyStrokes,
          ),
          SwitchListTile(
            title: Text(S.of(context).annotationMarginsTitle),
            subtitle: Text(S.of(context).annotationMarginsDescription),
            value: _annotationMargins,
            onChanged: _setAnnotationMargins,
          ),
          if (!kIsWeb) ...[
            _sectionTitle(context, S.of(context).settingsCacheSection),
            const NotebookCacheSettings(),
          ],
        ],
      ),
    );
  }

  Widget _themeSelector(BuildContext context, AppearanceController appearance) {
    final s = S.of(context);
    return ListTile(
      leading: const Icon(Icons.palette_outlined),
      title: Text(s.settingsTheme),
      trailing: DropdownButton<ThemeMode>(
        key: const ValueKey('appearanceThemeSelector'),
        value: appearance.mode,
        items: [
          DropdownMenuItem(
            value: ThemeMode.dark,
            child: Text(s.settingsThemeDark),
          ),
          DropdownMenuItem(
            value: ThemeMode.light,
            child: Text(s.settingsThemeLight),
          ),
          DropdownMenuItem(
            value: ThemeMode.system,
            child: Text(s.settingsThemeSystem),
          ),
        ],
        onChanged: (mode) async {
          if (mode == null) return;
          try {
            await appearance.setMode(mode);
          } catch (_) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(S.of(context).settingsThemeSaveFailed)),
              );
            }
          }
        },
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
    child: Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        color: Theme.of(context).colorScheme.primary,
        fontWeight: FontWeight.bold,
      ),
    ),
  );

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _annotationMargins =
          prefs.getBool(PreferencesKeys.kAnnotationMargins) ?? true;
      _drawWithStylusOnly =
          prefs.getBool(PreferencesKeys.kDrawWithStylusOnly) ?? false;
      _simplifyStrokes =
          prefs.getBool(PreferencesKeys.kSimplifyStrokes) ?? true;
      _stylusPressureSensitivity =
          prefs.getBool(PreferencesKeys.kStylusPressureSensitivity) ?? true;
    });
  }

  Future<void> _setAnnotationMargins(bool value) async {
    setState(() => _annotationMargins = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(PreferencesKeys.kAnnotationMargins, value);
  }

  Future<void> _setDrawWithStylusOnly(bool value) async {
    setState(() => _drawWithStylusOnly = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(PreferencesKeys.kDrawWithStylusOnly, value);
  }

  Future<void> _setSimplifyStrokes(bool value) async {
    setState(() => _simplifyStrokes = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(PreferencesKeys.kSimplifyStrokes, value);
  }

  Future<void> _setStylusPressureSensitivity(bool value) async {
    setState(() => _stylusPressureSensitivity = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(PreferencesKeys.kStylusPressureSensitivity, value);
  }
}
