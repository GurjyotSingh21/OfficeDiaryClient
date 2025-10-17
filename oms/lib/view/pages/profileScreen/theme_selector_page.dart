import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/blocs/theme/theme_bloc.dart';

class ThemeSelectorPage extends StatefulWidget {
  final String currentThemeName;

  const ThemeSelectorPage({super.key, required this.currentThemeName});

  @override
  State<ThemeSelectorPage> createState() => _ThemeSelectorPageState();
}

class _ThemeSelectorPageState extends State<ThemeSelectorPage> {
  late ThemeMode _selectedThemeMode;

  @override
  void initState() {
    super.initState();
    _selectedThemeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == widget.currentThemeName,
      orElse: () => ThemeMode.system,
    );
  }

  void _selectTheme(ThemeMode mode) {
    setState(() => _selectedThemeMode = mode);
    context.read<ThemeBloc>().add(ChangeTheme(themeMode: mode));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: const Text("Theme Settings")),
      body: Container(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Theme Preferences",
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              "Customize the look and feel of your workspace",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 20),

            // --- Buttons for Theme Modes ---
            _themeButton(
              icon: Icons.wb_sunny_outlined,
              label: "Light",
              value: ThemeMode.light,
            ),
            const SizedBox(height: 12),
            _themeButton(
              icon: Icons.nightlight_round,
              label: "Dark",
              value: ThemeMode.dark,
            ),
            const SizedBox(height: 12),
            _themeButton(
              icon: Icons.computer,
              label: "System",
              value: ThemeMode.system,
            ),
          ],
        ),
      ),
    );
  }

  Widget _themeButton({
    required IconData icon,
    required String label,
    required ThemeMode value,
  }) {
    final isSelected = _selectedThemeMode == value;
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () => _selectTheme(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.dividerColor.withValues(alpha: 0.4),
          ),
          color: isSelected
              ? theme.colorScheme.primary.withValues(alpha: 0.1)
              : Colors.transparent,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.iconTheme.color,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
