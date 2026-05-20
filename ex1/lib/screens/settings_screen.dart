import 'package:flutter/material.dart';
import '../services/prefs_service.dart';

class SettingsScreen extends StatefulWidget {
  final void Function(String) onThemeChanged;
  const SettingsScreen({super.key, required this.onThemeChanged});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _prefs = PrefsService();

  String _selectedTheme = 'system';
  String _selectedLanguage = 'en';

  @override
  void initState() {
    super.initState();
    _prefs.getTheme().then((v) => setState(() => _selectedTheme = v));
    _prefs.getLanguage().then((v) {
      final normalized = v == 'th' ? 'km' : v;
      if (v == 'th') {
        _prefs.setLanguage('km');
      }
      setState(() => _selectedLanguage = normalized);
    });
  }

  void _showConfirmation(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Theme Mode', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _selectedTheme,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            items: const [
              DropdownMenuItem(value: 'system', child: Text('System Default')),
              DropdownMenuItem(value: 'light', child: Text('Light')),
              DropdownMenuItem(value: 'dark', child: Text('Dark')),
            ],
            onChanged: (value) async {
              if (value == null) return;
              await _prefs.setTheme(value);
              setState(() => _selectedTheme = value);
              widget.onThemeChanged(value);
              _showConfirmation('Theme saved: $value');
            },
          ),
          const SizedBox(height: 24),
          const Text('Language', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _selectedLanguage,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            items: const [
              DropdownMenuItem(value: 'en', child: Text('English')),
              DropdownMenuItem(value: 'km', child: Text('Cambodia')),
              DropdownMenuItem(value: 'ja', child: Text('Japanese')),
            ],
            onChanged: (value) async {
              if (value == null) return;
              await _prefs.setLanguage(value);
              setState(() => _selectedLanguage = value);
              _showConfirmation('Language saved: $value');
            },
          ),
        ],
      ),
    );
  }
}
