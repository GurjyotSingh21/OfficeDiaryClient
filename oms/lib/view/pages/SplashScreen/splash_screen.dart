// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:oms/controllers/services/auth_instance.dart';

// class SplashScreen extends StatefulWidget {
//   const SplashScreen({Key? key}) : super(key: key);

//   @override
//   _SplashScreenState createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _controller;

//   // New animation setup for a cleaner sequence
//   late Animation<double> _logoFadeAnimation;
//   late Animation<Offset> _logoSlideAnimation;
//   late Animation<double> _textFadeAnimation;
//   late Animation<Offset> _textSlideAnimation;
//   late Animation<double> _loaderFadeAnimation;

//   @override
//   void initState() {
//     super.initState();

//     _controller = AnimationController(
//       duration: const Duration(milliseconds: 2500),
//       vsync: this,
//     );

//     // Animate the logo in (0ms - 1000ms)
//     _logoFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _controller,
//         curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
//       ),
//     );
//     _logoSlideAnimation = Tween<Offset>(
//             begin: const Offset(-0.5, 0), end: Offset.zero)
//         .animate(CurvedAnimation(
//       parent: _controller,
//       curve: const Interval(0.0, 0.4, curve: Curves.easeOutCubic),
//     ));

//     // Animate the text in after the logo (500ms - 1500ms)
//     _textFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _controller,
//         curve: const Interval(0.2, 0.6, curve: Curves.easeOut),
//       ),
//     );
//     _textSlideAnimation =
//         Tween<Offset>(begin: const Offset(0.5, 0), end: Offset.zero).animate(
//             CurvedAnimation(
//       parent: _controller,
//       curve: const Interval(0.2, 0.6, curve: Curves.easeOutCubic),
//     ));

//     // Animate the loader in at the end (1500ms - 2500ms)
//     _loaderFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _controller,
//         curve: const Interval(0.6, 1.0, curve: Curves.easeIn),
//       ),
//     );

//     _controller.forward();

//     // Navigate after 4 seconds
//     Timer(const Duration(seconds: 4), () {
//       if (mounted) {
//         Navigator.of(context).pushReplacement(
//           PageRouteBuilder(
//             pageBuilder: (context, animation, secondaryAnimation) =>
//                 AuthInstance(),
//             transitionsBuilder:
//                 (context, animation, secondaryAnimation, child) {
//               return FadeTransition(opacity: animation, child: child);
//             },
//             transitionDuration: const Duration(milliseconds: 800),
//           ),
//         );
//       }
//     });
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;

//     return Scaffold(
//       body: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             colors: [Colors.blue, Colors.deepPurpleAccent, Colors.deepPurple],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//         ),
//         child: Stack(
//           children: [
//             Center(
//               child: Padding(
//                 padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.1),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     // Animated Logo
//                     SlideTransition(
//                       position: _logoSlideAnimation,
//                       child: FadeTransition(
//                         opacity: _logoFadeAnimation,
//                         child: const Icon(
//                           Icons.apartment_rounded,
//                           size: 80.0,
//                           color: Colors.black,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 20),
//                     // Vertical Divider
//                     Container(
//                       height: 120,
//                       width: 1,
//                       color: Colors.white.withOpacity(0.3),
//                     ),
//                     const SizedBox(width: 20),
//                     // Animated Text
//                     Expanded(
//                       child: SlideTransition(
//                         position: _textSlideAnimation,
//                         child: FadeTransition(
//                           opacity: _textFadeAnimation,
//                           child: Column(
//                             mainAxisSize: MainAxisSize.min,
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               _buildProfessionalText('Office'),
//                               _buildProfessionalText('Management'),
//                               _buildProfessionalText('System'),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             // Animated Loader at the bottom
//             Align(
//               alignment: Alignment.bottomCenter,
//               child: Padding(
//                 padding: const EdgeInsets.only(bottom: 50.0),
//                 child: FadeTransition(
//                   opacity: _loaderFadeAnimation,
//                   child: const SizedBox(
//                     width: 24,
//                     height: 24,
//                     child: CircularProgressIndicator(
//                       valueColor:
//                           AlwaysStoppedAnimation<Color>(Colors.white54),
//                       strokeWidth: 2.0,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // Helper widget for the new professional text style
//   Widget _buildProfessionalText(String text) {
//     return Text(
//       text,
//       style: TextStyle(
//         fontFamily: 'Poppins',
//         fontSize: 22.0,
//         fontWeight: FontWeight.bold,
//         color: Colors.black,
//         letterSpacing: 1.2,
//         height: 1.3,
//       ),
//     );
//   }
// }



// lib/view/pages/splash_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
// Make sure this import path correctly points to your router constants file
import 'package:oms/controllers/router/router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  // Animation setup for a cleaner sequence
  late Animation<double> _logoFadeAnimation;
  late Animation<Offset> _logoSlideAnimation;
  late Animation<double> _textFadeAnimation;
  late Animation<Offset> _textSlideAnimation;
  late Animation<double> _loaderFadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    );

    // Animate the logo in (0ms - 1000ms)
    _logoFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
      ),
    );
    _logoSlideAnimation = Tween<Offset>(
            begin: const Offset(-0.5, 0), end: Offset.zero)
        .animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOutCubic),
    ));

    // Animate the text in after the logo (500ms - 1500ms)
    _textFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.2, 0.6, curve: Curves.easeOut),
      ),
    );
    _textSlideAnimation =
        Tween<Offset>(begin: const Offset(0.5, 0), end: Offset.zero).animate(
            CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.2, 0.6, curve: Curves.easeOutCubic),
    ));

    // Animate the loader in at the end (1500ms - 2500ms)
    _loaderFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.6, 1.0, curve: Curves.easeIn),
      ),
    );

    // *** MODIFIED NAVIGATION LOGIC ***
    // Listen for the animation to complete, then navigate using go_router.
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        // Use context.go() to navigate. This replaces the current screen (splash)
        // with the new one (home), so the user cannot press 'back' to return here.
        if (mounted) {
          context.go(AppPath.auth);
        }
      }
    });

    // Start the animation.
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue, Colors.deepPurpleAccent, Colors.deepPurple],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.1),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Animated Logo
                    SlideTransition(
                      position: _logoSlideAnimation,
                      child: FadeTransition(
                        opacity: _logoFadeAnimation,
                        child: const Icon(
                          Icons.apartment_rounded,
                          size: 80.0,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    // Vertical Divider
                    Container(
                      height: 120,
                      width: 1,
                      color: Colors.white.withOpacity(0.3),
                    ),
                    const SizedBox(width: 20),
                    // Animated Text
                    Expanded(
                      child: SlideTransition(
                        position: _textSlideAnimation,
                        child: FadeTransition(
                          opacity: _textFadeAnimation,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildProfessionalText('Office'),
                              _buildProfessionalText('Management'),
                              _buildProfessionalText('System'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Animated Loader at the bottom
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 50.0),
                child: FadeTransition(
                  opacity: _loaderFadeAnimation,
                  child: const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      valueColor:
                          AlwaysStoppedAnimation<Color>(Colors.white54),
                      strokeWidth: 2.0,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper widget for the professional text style
  Widget _buildProfessionalText(String text) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 22.0,
        fontWeight: FontWeight.bold,
        color: Colors.black,
        letterSpacing: 1.2,
        height: 1.3,
      ),
    );
  }
}