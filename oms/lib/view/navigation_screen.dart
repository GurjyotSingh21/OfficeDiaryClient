import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key, this.navigationShell});
  final StatefulNavigationShell? navigationShell;
  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  void _goBranch(int index) {
    widget.navigationShell!.goBranch(
      index,
      // A common pattern when using bottom navigation bars is to support
      // navigating to the initial location when tapping the item that is
      // already active. This example demonstrates how to support this behavior,
      // using the initialLocation parameter of goBranch.
      initialLocation: index == widget.navigationShell!.currentIndex,
      //initialLocation: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //Since we want this app bar to only be visible in homescreen
      //we will only write it's code in homescreen rather that here.
      // appBar: AppBar(
      //   leading: Image.asset(
      //     Theme.of(context).brightness == Brightness.dark
      //         ? "assets/logos/logo_img.png"
      //         : "assets/logos/oms_logo.png",
      //   ),
      //   title: Text(
      //     'OMS',
      //     style: TextStyle(
      //       color:
      //           Theme.of(context).appBarTheme.foregroundColor ??
      //           Theme.of(context).colorScheme.onSurface,
      //       fontWeight: FontWeight.bold,
      //       letterSpacing: 0.5,
      //     ),
      //   ),
      //   centerTitle: true,
      //   actions: [
      //     IconButton(
      //       icon: Icon(
      //         Icons.notifications_none_outlined,
      //         size: 27,
      //         color:
      //             Theme.of(context).appBarTheme.foregroundColor ??
      //             Theme.of(context).iconTheme.color,
      //       ),
      //       onPressed: () {},
      //     ),
      //   ],
      // ),
      body: widget.navigationShell,
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.task), label: 'Task'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Employee'),
          BottomNavigationBarItem(icon: Icon(Icons.man), label: 'Profile'),
        ],

        currentIndex: widget.navigationShell!.currentIndex,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Theme.of(context).brightness == Brightness.light
            ? Colors.grey.shade800
            : Colors.grey.shade400,
        onTap: (index) {
          _goBranch(index);
        },
      ),
    );
  }
}
