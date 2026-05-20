import 'package:flutter/material.dart';
import 'services/prefs_service.dart';
import 'screens/settings_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefsService = PrefsService();
  final savedTheme = await prefsService.getTheme();

  runApp(MyApp(initialThemeMode: savedTheme));
}

class MyApp extends StatefulWidget {
  final String initialThemeMode;
  const MyApp({super.key, this.initialThemeMode = 'system'});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late ThemeMode _themeMode;

  @override
  void initState() {
    super.initState();
    _themeMode = _themeModeFromString(widget.initialThemeMode);
  }

  ThemeMode _themeModeFromString(String value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  void _updateThemeMode(String newTheme) {
    setState(() {
      _themeMode = _themeModeFromString(newTheme);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Theme & Language Prefs',
      themeMode: _themeMode,
      theme: ThemeData.light(useMaterial3: true),
      darkTheme: ThemeData.dark(useMaterial3: true),
      home: SettingsScreen(onThemeChanged: _updateThemeMode),
    );
  }
}
