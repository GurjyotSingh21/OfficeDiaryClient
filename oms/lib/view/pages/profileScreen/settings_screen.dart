import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/main.dart';
import 'package:oms/blocs/theme/theme_bloc.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  ThemeMode _selectedThemeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    final state = context.read<ThemeBloc>().state;
    if (state is ThemeLoaded) {
      _selectedThemeMode = state.themeMode;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Settings"), centerTitle: true),
      body: BlocListener<ThemeBloc, ThemeState>(
        listener: (context, state) {
          if (state is ThemeLoaded) {
            setState(() {
              _selectedThemeMode = state.themeMode;
            });
          }
        },
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  ListTile(
                    leading: const Icon(Icons.lock_outline),
                    title: const Text("Change Password"),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.pushNamed(PathName.resetPassword),
                  ),
                  ListTile(
                    leading: const Icon(Icons.palette_outlined),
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
                        context.read<ThemeBloc>().add(
                          ChangeTheme(themeMode: result),
                        );
                      }
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.notifications_outlined),
                    title: const Text("Notification"),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.pushNamed(PathName.notification),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
