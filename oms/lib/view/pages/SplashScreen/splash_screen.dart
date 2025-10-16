//import 'package:flutter/material.dart';
//import 'package:go_router/go_router.dart';
//import 'package:oms/controllers/router/router.dart';
//import 'package:oms/view/widgets/threeBar_loading.dart';
//import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});

//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen> {
//   final FlutterSecureStorage _storage = const FlutterSecureStorage();

//   @override
//   void initState() {
//     super.initState();

//     // Navigate after a short delay
//     Future.delayed(const Duration(seconds: 2), () async {
//       if (!mounted) return;

//       final token = await _storage.read(key: 'jwt_token');
//       final role = await _storage.read(key: 'user_role');
//       if (token == null) {
//         context.go(AppPath.auth);
//       } else if (role == 'admin') {
//         context.go(AppPath.home);
//       } else {
//         context.go(AppPath.empHome);
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [Color(0xFF432DD7), Color(0xFF312C85)],
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//           ),
//         ),
//         child: Stack(
//           children: [
//             Center(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Image.asset('assets/logos/primedesk_logo.png', height: 90),
//                   const SizedBox(height: 16),

//                   // App name
//                   Text(
//                     "Office Dairy",
//                     style: TextStyle(
//                       fontSize: 22,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             // Loader pinned to bottom
//             Positioned(
//               bottom: 60,
//               left: 0,
//               right: 0,
//               child: const Center(child: ThreeBarLoading()),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:oms/view/widgets/threeBar_loading.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF432DD7), Color(0xFF312C85)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset('assets/logos/primedesk_logo.png', height: 90),
                  const SizedBox(height: 16),
                  const Text(
                    "Office Dairy",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const Positioned(
              bottom: 60,
              left: 0,
              right: 0,
              child: Center(child: ThreeBarLoading()),
            ),
          ],
        ),
      ),
    );
  }
}
