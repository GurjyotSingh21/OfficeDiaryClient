import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '/blocs/auth/auth_bloc.dart';
import '/controllers/services/auth_service.dart';
import '/controllers/router/router.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '/view/widgets/toast.dart';
import 'package:toastification/toastification.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authBloc = context.read<AuthBloc>();
    final AuthService authService = AuthService(authBloc: authBloc);
    final authState = context.watch<AuthBloc>().state;
    if (authState is Authenticated) {
      final user = authState.user;
      final profile = user?['profilePic'] ?? "";
      final displayName = user?['name'] ?? "User";
      final role = authState.role;
      final rawDate = user?['dateOfJoining'] ?? "";
      final parsedDate = DateTime.tryParse(rawDate ?? '');
      final formattedDate = parsedDate != null
          ? DateFormat('dd-MMM-yyyy').format(parsedDate)
          : 'Unknown';

      final displayText = "Joined since: $formattedDate";

      return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: const Text("Profile"),
          centerTitle: true,
          elevation: 0,
        ),
        body: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 180,
                  color: theme.brightness == Brightness.light
                      ? Color.fromRGBO(183, 183, 179, 1)
                      : Color.fromRGBO(35, 35, 35, 1),
                ),
                Positioned(
                  bottom: -75,
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      GestureDetector(
                        onTap: () {}, // Tap entire photo
                        child: Container(
                          width: 128,
                          height: 128,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: theme.brightness == Brightness.light
                                ? Colors.white
                                : const Color(0xFF121212),
                            border: Border.all(
                              color: Colors.transparent,
                              width: 8,
                            ),
                          ),
                          child: ClipOval(
                            child: profile != null && profile.isNotEmpty
                                ? CachedNetworkImage(
                                    imageUrl: profile,
                                    width: 128,
                                    height: 128,
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => Center(
                                      child: CircularProgressIndicator(
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                    errorWidget: (context, url, error) =>
                                        Container(
                                          width: 128,
                                          height: 128,
                                          color: theme.colorScheme.primary
                                              .withValues(alpha: 0.1),
                                          alignment: Alignment.center,
                                          child: Text(
                                            displayName.isNotEmpty
                                                ? displayName[0].toUpperCase()
                                                : '?',
                                            style: TextStyle(
                                              fontSize: 48,
                                              fontWeight: FontWeight.bold,
                                              color: theme.colorScheme.primary,
                                            ),
                                          ),
                                        ),
                                  )
                                : Container(
                                    width: 128,
                                    height: 128,
                                    color: theme.colorScheme.primary.withValues(
                                      alpha: 0.1,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      displayName.isNotEmpty
                                          ? displayName[0].toUpperCase()
                                          : '?',
                                      style: TextStyle(
                                        fontSize: 48,
                                        fontWeight: FontWeight.bold,
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 90),
            Text(
              displayName,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              role.toTitleCase,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            Text(
              displayText,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30.0),
              child: Column(
                children: [
                  _buildMenuItem(
                    context,
                    icon: Icons.person_outline,
                    title: "My Account",
                    onTap: () {
                      context.pushNamed(PathName.myAccount);
                    },
                  ),
                  _divider(),
                  _buildMenuItem(
                    context,
                    icon: Icons.settings_outlined,
                    title: "Settings",
                    onTap: () {
                      context.pushNamed(PathName.settings);
                    },
                  ),
                  _divider(),
                  _buildMenuItem(
                    context,
                    icon: Icons.support_agent,
                    title: "Help & Support",
                    onTap: () => context.goNamed(PathName.helpSupport),
                  ),
                  _divider(),
                  _buildMenuItem(
                    context,
                    icon: Icons.info_outline,
                    title: "About",
                    onTap: () => context.goNamed(PathName.about),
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
                            borderRadius: BorderRadius.circular(6),
                          ),
                          title: const Text(
                            'Log out',
                            style: TextStyle(fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                          content: const Text(
                            'Are you sure you want to log out? You\'ll need to login again to use the app.',
                            textAlign: TextAlign.center,
                          ),
                          actions: [
                            Row(
                              children: [
                                Expanded(
                                  child: TextButton(
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      backgroundColor:
                                          theme.colorScheme.primary,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                    ),
                                    onPressed: () =>
                                        Navigator.of(context).pop(),
                                    child: const Text('Cancel'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextButton(
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.red,
                                      side: const BorderSide(color: Colors.red),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                    ),
                                    onPressed: () async {
                                      Navigator.of(context).pop();
                                      final res = await authService.logout();
                                      if (!mounted) return;
                                      if (res == null) {
                                        showToast(
                                          context,
                                          "Success",
                                          "You have been signed out.",
                                          ToastificationType.success,
                                        );
                                        if (!context.mounted) return;
                                        context.goNamed(PathName.auth);
                                      } else {
                                        showToast(
                                          context,
                                          "Error",
                                          res,
                                          ToastificationType.error,
                                        );
                                      }
                                    },
                                    child: const Text('Log out'),
                                  ),
                                ),
                              ],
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
    return const Center(child: CircularProgressIndicator());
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

extension StringCasingExtension on String {
  String get toCapitalized =>
      length > 0 ? '${this[0].toUpperCase()}${substring(1).toLowerCase()}' : '';
  String get toTitleCase => replaceAll(
    RegExp(' +'),
    ' ',
  ).split(' ').map((str) => str.toCapitalized).join(' ');
}
