import 'dart:math';
import 'package:oms/controllers/router/router.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key, this.navigationShell, this.role});
  final StatefulNavigationShell? navigationShell;
  final String? role;
  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  @override
  void initState() {
    super.initState();
    _redirectToRoleHome();
  }

  void _redirectToRoleHome() {
    if (widget.role == 'admin') {
      context.go(AppPath.home);
    } else {
      context.go(AppPath.empHome);
    }
  }

  void _goBranch(int index) {
    if (index == 0) {
      // 👇 Always send to the correct home depending on role
      if (widget.role == 'admin') {
        context.go(AppPath.home);
      } else {
        context.go(AppPath.empHome);
      }
    } else {
      widget.navigationShell!.goBranch(
        index,
        initialLocation: index == widget.navigationShell!.currentIndex,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
        onTap: (index) => _goBranch(index),
      ),
    );
  }
}
