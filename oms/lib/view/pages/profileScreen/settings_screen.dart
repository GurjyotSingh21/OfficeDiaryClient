import 'dart:ffi';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:oms/main.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  ThemeMode _selectedThemeMode = ThemeMode.system; // default fallback

  @override
  void initState() {
    super.initState();
    _loadTheme(); // load theme when settings page starts
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final savedThemeIndex = prefs.getInt('themeMode') ?? 0;

    setState(() {
      _selectedThemeMode = ThemeMode.values[savedThemeIndex];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Settings"), centerTitle: true),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 16),
              children: [
                ListTile(
                  title: const Text("Change Password"),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.pushNamed(PathName.resetPassword),
                ),
                ListTile(
                  title: const Text("Theme"),
                  subtitle: Text(
                    _selectedThemeMode == ThemeMode.light
                        ? "Light"
                        : _selectedThemeMode == ThemeMode.system
                        ? "System"
                        : "Dark",
                  ),
                  subtitleTextStyle: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final result = await context.pushNamed(
                      PathName.selectTheme,
                      extra: _selectedThemeMode.name,
                    );

                    if (result is ThemeMode) {
                      setState(() => _selectedThemeMode = result);
                      // Optional: persist or apply theme globally
                      MyApp.of(context)?.changeTheme(result);
                    }
                  },
                ),
                ListTile(
                  title: const Text("Notification"),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.pushNamed(PathName.notification),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
