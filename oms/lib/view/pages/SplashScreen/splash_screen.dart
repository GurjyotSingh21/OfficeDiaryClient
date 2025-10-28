import 'package:flutter/material.dart';
import 'package:oms/view/widgets/threeBar_loading.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/logos/officediary_logo.png',
                  height: MediaQuery.of(context).size.height * 0.2,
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
    );
  }
}
