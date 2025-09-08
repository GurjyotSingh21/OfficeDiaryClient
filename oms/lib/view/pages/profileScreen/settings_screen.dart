import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'theme_selector_page.dart'; // new file for selecting theme

class SettingsPage extends StatefulWidget {
  final ValueChanged<ThemeMode> onThemeChanged;

  const SettingsPage({super.key, required this.onThemeChanged});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final TextEditingController _searchController = TextEditingController();
  ThemeMode _selectedThemeMode = ThemeMode.system;
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Sync with current theme
    final brightness = Theme.of(context).brightness;
    _selectedThemeMode = brightness == Brightness.dark
        ? ThemeMode.dark
        : ThemeMode.light;
  }

  void _openThemeSelector() async {
    final result = await Navigator.push<ThemeMode>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ThemeSelectorPage(currentTheme: _selectedThemeMode),
      ),
    );

    if (result != null) {
      setState(() => _selectedThemeMode = result);
      widget.onThemeChanged(result);
    }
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
                // Theme option
                if (_searchController.text.isEmpty ||
                    "theme dark light mode".contains(
                      _searchController.text.toLowerCase(),
                    ))
                  ListTile(
                    title: const Text("Reset Password"),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.pushNamed(PathName.resetPassword),
                  ),
                ListTile(
                  title: const Text("Theme"),
                  // subtitle: Text(
                  //   _selectedThemeMode == ThemeMode.light
                  //       ? "Light"
                  //       : _selectedThemeMode == ThemeMode.system
                  //       ? "System default"
                  //       : _selectedThemeMode == ThemeMode.dark
                  //       ? "Dark"
                  //       : "",
                  // ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _openThemeSelector,
                ),
                ListTile(
                  title: const Text("Notification"),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _openThemeSelector,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
