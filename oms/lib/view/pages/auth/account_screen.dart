// import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/widgets.dart';
// import 'package:oms/controllers/services/auth_service.dart';
// import 'package:oms/view/pages/auth/login_screen.dart';
// import 'package:oms/view/widgets/snackbars.dart';

// class AccountScreen extends StatefulWidget {
//   const AccountScreen({super.key});

//   @override
//   State<AccountScreen> createState() => _AccountScreenState();
// }

// class _AccountScreenState extends State<AccountScreen> {
//   final AuthService _authService = AuthService();
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Center(
//         child: ElevatedButton(onPressed: ()async{
//           final res =await _authService.logout();
//           if(res == null){
//             showAwesomeSnackBar(context, "Logout", "SignOut Succesfull", ContentType.success);
//             Navigator.push(context, MaterialPageRoute(builder: (context)=>LoginScreen()));
//           }else{
//             showAwesomeSnackBar(context, "Logout", "$res", ContentType.failure);
//           }
//         }, child: Text("Logout"),style: ButtonStyle(backgroundColor: MaterialStateProperty.all(Colors.red)),),
//       ),
//     );
//   }
// }


import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; // Import go_router
import 'package:oms/controllers/services/auth_service.dart';
import 'package:oms/view/pages/auth/login_screen.dart';
import 'package:oms/view/widgets/snackbars.dart';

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
  final List<Map<String, dynamic>> _menuItems = [
    {
      'icon': Icons.person_outline,
      'title': 'Edit Profile',
      'onTap': (BuildContext context) => showAwesomeSnackBar(context, "Info", "Edit Profile tapped!", ContentType.help),
    },
    {
      'icon': Icons.settings_outlined,
      'title': 'Settings',
      'onTap': (BuildContext context) => showAwesomeSnackBar(context, "Info", "Settings tapped!", ContentType.help),
    },
    {
      'icon': Icons.notifications_outlined,
      'title': 'Notifications',
      'onTap': (BuildContext context) => showAwesomeSnackBar(context, "Info", "Notifications tapped!", ContentType.help),
    },
    {
      'icon': Icons.help_outline,
      'title': 'Help & Support',
      'onTap': (BuildContext context) => showAwesomeSnackBar(context, "Info", "Help & Support tapped!", ContentType.help),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Account"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Theme.of(context).textTheme.bodyLarge?.color,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),

              // --- User Profile Header ---
              // CircleAvatar(
              //   radius: 50,
              //   backgroundImage: NetworkImage(_profileImageUrl),
              //   backgroundColor: Colors.grey.shade200,
              // ),
              const SizedBox(height: 16),
              Text(
                _userName,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                _userEmail,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),

              // --- Menu Items List ---
              ..._menuItems.map((item) {
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: Icon(item['icon'] as IconData, color: Theme.of(context).primaryColor),
                    title: Text(item['title'] as String),
                    trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                    onTap: () => item['onTap'](context),
                  ),
                );
              }).toList(),
              
              const SizedBox(height: 24),

              // --- Logout Button ---
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.logout),
                  label: const Text("Logout"),
                  onPressed: () async {
                    final res = await _authService.logout();
                    if (!mounted) return; // Always check mounted after async calls

                    if (res == null) {
                      showAwesomeSnackBar(context, "Success", "You have been signed out.", ContentType.success);
                     Navigator.push(context, MaterialPageRoute(builder: (context)=>LoginScreen()));
                    } else {
                      showAwesomeSnackBar(context, "Error", res, ContentType.failure);
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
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