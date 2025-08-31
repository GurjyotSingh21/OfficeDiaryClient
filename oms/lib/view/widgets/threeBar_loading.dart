import 'dart:async';
import 'package:flutter/material.dart';

class ThreeBarLoading extends StatefulWidget {
  const ThreeBarLoading({super.key});

  @override
  State<ThreeBarLoading> createState() => _ThreeBarLoadingState();
}

class _ThreeBarLoadingState extends State<ThreeBarLoading> {
  int activeIndex = 0;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 300), (timer) {
      setState(() {
        activeIndex = (activeIndex + 1) % 3;
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 6,
          height: activeIndex == index ? 20 : 10,
          decoration: BoxDecoration(
            color: activeIndex == index
                ? isDark
                      ? Colors.white
                      : Colors.white70
                : const Color.fromARGB(255, 127, 127, 127),
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}
