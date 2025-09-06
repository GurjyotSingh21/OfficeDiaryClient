import 'package:flutter/material.dart';

class ThemeSelectorPage extends StatefulWidget {
  final ThemeMode currentTheme;

  const ThemeSelectorPage({super.key, required this.currentTheme});

  @override
  State<ThemeSelectorPage> createState() => _ThemeSelectorPageState();
}

class _ThemeSelectorPageState extends State<ThemeSelectorPage> {
  late ThemeMode _selectedThemeMode;

  @override
  void initState() {
    super.initState();
    _selectedThemeMode = widget.currentTheme;
  }

  void _selectTheme(ThemeMode mode) {
    setState(() => _selectedThemeMode = mode);
    Navigator.pop(context, mode); // send back selected theme
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Choose Theme")),
      body: ListView(
        // padding: EdgeInsets.symmetric(horizontal: 30, vertical: 16),
        children: [
          RadioListTile<ThemeMode>(
            title: const Text("System Default"),
            value: ThemeMode.system,
            groupValue: _selectedThemeMode,
            onChanged: (value) => _selectTheme(value!),
          ),
          RadioListTile<ThemeMode>(
            title: const Text("Light"),
            value: ThemeMode.light,
            groupValue: _selectedThemeMode,
            onChanged: (value) => _selectTheme(value!),
          ),
          RadioListTile<ThemeMode>(
            title: const Text("Dark"),
            value: ThemeMode.dark,
            groupValue: _selectedThemeMode,
            onChanged: (value) => _selectTheme(value!),
          ),
        ],
      ),
    );
  }
}
