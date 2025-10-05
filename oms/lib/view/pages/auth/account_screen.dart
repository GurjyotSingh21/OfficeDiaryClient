import 'dart:io';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:oms/controllers/services/auth_service.dart';
import 'package:oms/view/widgets/snackbars.dart';
import 'package:oms/controllers/router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:go_router/go_router.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final AuthService _authService = AuthService();
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    print("The Image Picker Called");
    final result = await showModalBottomSheet<_PickAction?>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choose from Gallery'),
                onTap: () => Navigator.of(ctx).pop(_PickAction.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take a Photo'),
                onTap: () => Navigator.of(ctx).pop(_PickAction.camera),
              ),
              if (_profileImage != null)
                ListTile(
                  leading: Icon(Icons.delete, color: theme.colorScheme.error),
                  title: Text(
                    'Remove Photo',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  onTap: () => Navigator.of(ctx).pop(_PickAction.remove),
                ),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.close),
                title: const Text('Cancel'),
                onTap: () => Navigator.of(ctx).pop(null),
              ),
            ],
          ),
        );
      },
    );

    try {
      if (result == null) return;

      if (result == _PickAction.remove) {
        setState(() {
          _profileImage = null;
        });
        try {
          AppGoRouter.authNotifier.updateUser({'image': null});
        } catch (_) {}
        showAwesomeSnackBar(
          context,
          "Removed",
          "Profile photo removed.",
          ContentType.warning,
        );
        return;
      }

      final source = result == _PickAction.camera
          ? ImageSource.camera
          : ImageSource.gallery;
      final pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        setState(() {
          _profileImage = File(pickedFile.path);
          print("The picked image path: ${pickedFile.path} and $_profileImage");
          _profileImage!.readAsBytes().then((bytes) {
            print("Picked image size: ${bytes.lengthInBytes} bytes");
          });
        });
        try {
          // Add BackEnd Logic to update the User Profile Picture
        } catch (_) {}
        showAwesomeSnackBar(
          context,
          "Success",
          "Profile photo updated.",
          ContentType.success,
        );
      }
    } catch (e, st) {
      debugPrint("Image pick error: $e\n$st");
      showAwesomeSnackBar(
        context,
        "Error",
        "Could not pick image. Please check permissions.",
        ContentType.failure,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = AppGoRouter.authNotifier;
    final user = auth.user;
    final profile = user?['profilePic'] ?? "";
    final displayName = user?['name'] ?? "User";
    final role = auth.userRole ?? "Unknown";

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
              Container(height: 180, color: theme.colorScheme.primary),
              Positioned(
                bottom: -75,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    GestureDetector(
                      onTap: () {}, // 👈 tap entire photo
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(260),
                          color: theme.brightness == Brightness.light
                              ? Colors.white
                              : const Color(0xFF121212),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(260),
                          child: profile != null && profile.isNotEmpty
                              ? Image.network(
                                  profile!,
                                  width: 120,
                                  height: 138,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  width: 120,
                                  height: 138,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.primary.withOpacity(0.1),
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
                    // Positioned(
                    //   bottom: 8,
                    //   right: 8,
                    //   child: InkWell(
                    //     borderRadius: BorderRadius.circular(24),
                    //     onTap: (){}, // 👈 tap camera icon also works
                    //     child: CircleAvatar(
                    //       radius: 18,
                    //       backgroundColor: theme.colorScheme.primary,
                    //       child: const Icon(Icons.camera_alt,
                    //           color: Colors.white, size: 18),
                    //     ),
                    //   ),
                    // ),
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
            role.toUpperCase(),
            style: theme.textTheme.titleMedium?.copyWith(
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
                  icon: Icons.info_outline,
                  title: "Help & Support",
                  onTap: () => context.goNamed(PathName.helpSupport),
                ),
                _divider(),
                _buildMenuItem(
                  context,
                  icon: Icons.info_outline,
                  title: "About PrimeDesk",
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
                                    backgroundColor: theme.colorScheme.primary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                  onPressed: () => Navigator.of(context).pop(),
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
                                    final res = await _authService.logout();
                                    if (!mounted) return;
                                    if (res == null) {
                                      showAwesomeSnackBar(
                                        context,
                                        "Success",
                                        "You have been signed out.",
                                        ContentType.success,
                                      );
                                      if (!context.mounted) return;
                                      context.goNamed(PathName.auth);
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

enum _PickAction { gallery, camera, remove }
