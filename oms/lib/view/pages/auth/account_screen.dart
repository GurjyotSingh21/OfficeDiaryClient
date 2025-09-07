import 'dart:io';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/material.dart';
import 'package:oms/main.dart';
import 'package:oms/controllers/services/auth_service.dart';
import 'package:oms/view/pages/auth/login_screen.dart';
import 'package:oms/view/widgets/snackbars.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:go_router/go_router.dart';

class AccountScreen extends StatefulWidget {
  final String name;
  final String role;
  final String dob;
  final File? image;

  const AccountScreen({
    super.key,
    required this.name,
    required this.role,
    required this.dob,
    this.image,
  });

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final AuthService _authService = AuthService();

  bool _notificationsEnabled = false;

  // Profile data (default values)
  String _name = "Tonald Drump";
  String _role = "Developer";
  String _dob = "01/01/2000";
  File? _profileImage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Profile"),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          // --- Profile Header ---
          Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Container(height: 170, color: theme.colorScheme.primary),
              Positioned(
                bottom: -75,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: theme.brightness == Brightness.light
                            ? Colors.white
                            : Colors.black,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: _profileImage != null
                            ? Image.file(
                                _profileImage!,
                                width: 120,
                                height: 138,
                                fit: BoxFit.cover,
                              )
                            : Image.asset(
                                'assets/ProfilePhoto.JPG',
                                width: 120,
                                height: 138,
                                fit: BoxFit.cover,
                              ),
                      ),
                    ),

                    // Edit button -> Go to MyAccountScreen
                    // Container(
                    //   width: 33,
                    //   height: 33,
                    //   decoration: BoxDecoration(
                    //     borderRadius: BorderRadius.circular(10),
                    //     color: theme.colorScheme.primary,
                    //   ),
                    //   child: IconButton(
                    //     icon: const Icon(
                    //       Icons.mode_edit_outlined,
                    //       color: Colors.white,
                    //       size: 22,
                    //     ),
                    //     onPressed: () {
                    //       context
                    //           .pushNamed(
                    //             PathName.myAccount,
                    //             extra: {
                    //               "name": _name,
                    //               "role": _role,
                    //               "dob": _dob,
                    //               "image": _profileImage,
                    //             },
                    //           )
                    //           .then((value) {
                    //             if (value != null && mounted) {
                    //               final data = value as Map<String, dynamic>;

                    //               setState(() {
                    //                 _name = data["name"];
                    //                 _role = data["role"];
                    //                 _dob = data["dob"];
                    //                 _profileImage = data["image"];
                    //               });
                    //             }
                    //           });
                    //     },
                    //   ),
                    // ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 70),
          // --- Profile Info ---
          Text(
            _name,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            _role,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          Text("DOB: $_dob", style: theme.textTheme.bodySmall),

          const SizedBox(height: 20),

          // --- Menu Items ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30.0),
            child: Column(
              children: [
                _buildMenuItem(
                  context,
                  icon: Icons.person_outline,
                  title: "My Account",
                  onTap: () {
                    context
                        .pushNamed(
                          PathName.myAccount,
                          extra: {
                            "name": _name,
                            "role": _role,
                            "dob": _dob,
                            "image": _profileImage,
                          },
                        )
                        .then((value) {
                          if (value != null && mounted) {
                            final data = value as Map<String, dynamic>;

                            setState(() {
                              _name = data["name"];
                              _role = data["role"];
                              _dob = data["dob"];
                              _profileImage = data["image"];
                            });
                          }
                        });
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
                SwitchListTile.adaptive(
                  value: _notificationsEnabled,
                  onChanged: (value) {
                    setState(() => _notificationsEnabled = value);
                  },
                  secondary: const Icon(Icons.notifications_outlined),
                  title: const Text("Notifications"),
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: Colors.deepPurpleAccent,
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
                              backgroundColor: theme.colorScheme.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () => Navigator.of(context).pop(),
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
                              Navigator.of(context).pop();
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
                                    builder: (context) => const LoginScreen(),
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
