import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/view/widgets/threeBar_loading.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // Navigate after a short delay
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;

      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) {
        context.go(AppPath.auth);
      } else {
        context.go(AppPath.home);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        color: const Color.fromARGB(255, 76, 66, 211),
        child: Stack(
          children: [
            // Centered Logo + Text
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logo (different for light/dark mode)
                  Image.asset(
                    isDarkMode
                        ? 'assets/logos/splashscreen_logo_dark.png'
                        : 'assets/logos/splashscreen_logo_dark.png', //light if two logos
                    height: 90,
                  ),
                  const SizedBox(height: 16),

                  // App name
                  Text(
                    "PrimeDesk",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            // Loader pinned to bottom
            Positioned(
              bottom: 60,
              left: 0,
              right: 0,
              child: const Center(child: ThreeBarLoading()),
            ),
          ],
        ),
      ),
    );
  }
}
