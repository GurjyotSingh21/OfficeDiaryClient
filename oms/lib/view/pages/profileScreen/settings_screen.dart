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
      appBar: AppBar(title: const Text("Settings and activity")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              focusNode: _searchFocusNode,
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search settings",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (_) => setState(() {}),
              onTapOutside: (_) => _searchFocusNode.unfocus(),
            ),
          ),

          Expanded(
            child: ListView(
              // padding: EdgeInsets.symmetric(horizontal: 30),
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
