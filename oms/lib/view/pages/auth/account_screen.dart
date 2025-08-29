import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/material.dart';
import 'package:oms/main.dart';
import 'package:go_router/go_router.dart'; // Import go_router
import 'package:oms/controllers/services/auth_service.dart';
import 'package:oms/view/pages/auth/login_screen.dart';
import 'package:oms/view/widgets/snackbars.dart';
import 'package:oms/view/pages/profileScreen/settings_screen.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final AuthService _authService = AuthService();

  // --- Mock Data ---
  final String _userName = "Ram";
  final String _userEmail = "satyaramkumar7060@gmail.com";
  // final String _profileImageUrl = "https://png.pngtree.com/png-vector/20231019/ourmid/pngtree-user-profile-avatar-png-image_10211467.png"; // A placeholder image URL

  // Menu items data
  final List<Map<String, dynamic>> _menuItems = [];

  @override
  void initState() {
    super.initState();
    _menuItems.addAll([
      {
        'icon': Icons.person_outline,
        'title': 'Edit Profile',
        'onTap': (BuildContext context) => showAwesomeSnackBar(
          context,
          "Info",
          "Edit Profile tapped!",
          ContentType.help,
        ),
      },
      {
        'icon': Icons.settings_outlined,
        'title': 'Settings',
        'onTap': (BuildContext context) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SettingsPage(
                onThemeChanged: (mode) {
                  // ✅ Correct: use the public helper
                  MyApp.of(context)?.changeTheme(mode);
                },
              ),
            ),
          );
        },
      },
      {
        'icon': Icons.notifications_outlined,
        'title': 'Notifications',
        'onTap': (BuildContext context) => showAwesomeSnackBar(
          context,
          "Info",
          "Notifications tapped!",
          ContentType.help,
        ),
      },
      {
        'icon': Icons.help_outline,
        'title': 'Help & Support',
        'onTap': (BuildContext context) => showAwesomeSnackBar(
          context,
          "Info",
          "Help & Support tapped!",
          ContentType.help,
        ),
      },
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Account"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: theme.appBarTheme.backgroundColor,
        foregroundColor: theme.appBarTheme.foregroundColor,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),

              // CircleAvatar(
              //   radius: 50,
              //   backgroundImage: NetworkImage(_profileImageUrl),
              //   backgroundColor: Colors.grey.shade200,
              // ),
              const SizedBox(height: 16),
              Text(
                _userName,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _userEmail,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.textTheme.bodySmall?.color,
                ),
              ),
              const SizedBox(height: 24),
              Divider(color: theme.dividerColor),
              const SizedBox(height: 16),

              // --- Menu Items ---
              ..._menuItems.map((item) {
                return Card(
                  elevation: theme.cardTheme.elevation ?? 1,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        theme.cardTheme.shape is RoundedRectangleBorder
                        ? (theme.cardTheme.shape as RoundedRectangleBorder)
                              .borderRadius
                        : BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: Icon(
                      item['icon'] as IconData,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(
                      item['title'] as String,
                      style: theme.textTheme.bodyLarge,
                    ),
                    trailing: Icon(
                      Icons.chevron_right,
                      color: theme.iconTheme.color?.withOpacity(0.6),
                    ),
                    onTap: () => item['onTap'](context),
                  ),
                );
              }),
              const SizedBox(height: 24),

              // --- Logout Button ---
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.logout),
                  label: const Text("Logout"),
                  onPressed: () async {
                    final res = await _authService.logout();
                    if (!mounted)
                      return; // Always check mounted after async calls

                    if (res == null) {
                      showAwesomeSnackBar(
                        context,
                        "Success",
                        "You have been signed out.",
                        ContentType.success,
                      );
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => LoginScreen()),
                      );
                    } else {
                      showAwesomeSnackBar(
                        context,
                        "Error",
                        res,
                        ContentType.failure,
                      );
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: BorderSide(color: theme.colorScheme.error),
                    foregroundColor: theme.colorScheme.error,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
