import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/material.dart';
import 'package:oms/main.dart';
import 'package:oms/controllers/services/auth_service.dart';
import 'package:oms/view/pages/auth/login_screen.dart';
import 'package:oms/view/widgets/snackbars.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:go_router/go_router.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final AuthService _authService = AuthService();

  bool _notificationsEnabled = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.brightness == Brightness.light
          ? Colors.grey[100]
          : Colors.black,
      // extend body behind AppBar
      extendBodyBehindAppBar: true,

      appBar: AppBar(
        title: const Text("My Profile"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent, // transparent appbar (Profile)
      ),

      body: Column(
        children: [
          // Stack for colored header + profile image
          Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              // --- Top background (AppBar area color) ---
              Container(
                height: 140, // height of top section
                color: theme.brightness == Brightness.light
                    ? Colors.white
                    : const Color.fromARGB(255, 22, 22, 22),
              ),
              // --- Profile Image with overlap ---
              Positioned(
                bottom: -80, // pushes half image down
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: theme.brightness == Brightness.light
                            ? Colors.grey[100]
                            : Colors.black,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          'assets/ProfilePhoto.JPG',
                          width: 120,
                          height: 138,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),

                    // Edit button
                    Container(
                      width: 33,
                      height: 33,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: theme.colorScheme.primary,
                      ),
                      child: IconButton(
                        icon: Icon(
                          Icons.mode_edit_outlined,
                          color: Colors.white,
                          size: 22,
                        ),
                        onPressed: () {
                          showAwesomeSnackBar(
                            context,
                            "Info",
                            "Edit profile tapped!",
                            ContentType.help,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 80), // spacing for image overlap
          // --- Profile Info ---
          Text("Tonald Drump", style: theme.textTheme.titleLarge),
          Text(
            "Junior Full Stack Developer",
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          // const SizedBox(height: 12),
          // Text(
          //   _userName,
          //   style: theme.textTheme.titleMedium?.copyWith(
          //     fontWeight: FontWeight.bold,
          //   ),
          // ),
          // Text(
          //   _userRole,
          //   style: theme.textTheme.bodyMedium?.copyWith(
          //     color: theme.colorScheme.primary,
          //   ),
          // ),
          // const SizedBox(height: 20),

          // --- Menu Items ---
          Expanded(
            child: ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30.0),
                  child: Column(
                    children: [
                      _buildMenuItem(
                        context,
                        icon: Icons.person_outline,
                        title: "My Account",
                        onTap: () {
                          showAwesomeSnackBar(
                            context,
                            "Info",
                            "My Account tapped!",
                            ContentType.help,
                          );
                        },
                      ),
                      _divider(),
                      _buildMenuItem(
                        context,
                        icon: Icons.settings_outlined,
                        title: "Settings",
                        onTap: () {
                          context.pushNamed(
                            PathName.settings,
                            extra: (ThemeMode mode) {
                              MyApp.of(context)?.changeTheme(mode);
                            },
                          );
                        },
                      ),
                      _divider(),
                      SwitchListTile(
                        value: _notificationsEnabled,
                        onChanged: (value) {
                          setState(() => _notificationsEnabled = value);
                        },
                        secondary: const Icon(Icons.notifications_outlined),
                        title: const Text("Notifications"),
                        contentPadding: EdgeInsets.zero,
                      ),
                      _divider(),
                      _buildMenuItem(
                        context,
                        icon: Icons.help_outline,
                        title: "Help & Support",
                        onTap: () {
                          showAwesomeSnackBar(
                            context,
                            "Info",
                            "Help & Support tapped!",
                            ContentType.help,
                          );
                        },
                      ),
                      _divider(),
                      _buildMenuItem(
                        context,
                        icon: Icons.info_outline,
                        title: "About PrimeDesk",
                        onTap: () {
                          showAwesomeSnackBar(
                            context,
                            "Info",
                            "About tapped!",
                            ContentType.help,
                          );
                        },
                      ),
                      _divider(),
                      _buildMenuItem(
                        context,
                        icon: Icons.logout,
                        title: "Logout",
                        isLogout: true,
                        onTap: () async {
                          // show confirmation dialog before logging out
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (context) => AlertDialog(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              title: const Text(
                                'Log out',
                                style: TextStyle(fontWeight: FontWeight.bold),
                                textAlign: TextAlign.center,
                              ),
                              content: const Text(
                                'Are you sure you want to log out? You\'ll need to login again to use the app.',
                              ),
                              actions: [
                                TextButton(
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    backgroundColor: theme
                                        .colorScheme
                                        .primary, // purple background
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  onPressed: () => Navigator.of(
                                    context,
                                  ).pop(), // just close dialog
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.red,
                                    side: const BorderSide(color: Colors.red),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  onPressed: () async {
                                    Navigator.of(
                                      context,
                                    ).pop(); // close dialog first

                                    final res = await _authService.logout();
                                    if (!mounted) return;

                                    if (res == null) {
                                      showAwesomeSnackBar(
                                        context,
                                        "Success",
                                        "You have been signed out.",
                                        ContentType.success,
                                      );
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const LoginScreen(),
                                        ),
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
                                  child: const Text('Log out'),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isLogout = false,
  }) {
    final theme = Theme.of(context);
    final color = isLogout ? theme.colorScheme.error : theme.iconTheme.color;

    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        title,
        style: TextStyle(
          color: isLogout ? theme.colorScheme.error : null,
          fontWeight: isLogout ? FontWeight.bold : null,
        ),
      ),
      trailing: isLogout ? null : const Icon(Icons.chevron_right),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _divider() {
    return Divider(color: Colors.grey.shade300, thickness: 1, height: 1);
  }
}
