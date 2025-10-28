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
    final Color selectedColor = Theme.of(context).colorScheme.primary;
    final Color unselectedColor =
        Theme.of(context).brightness == Brightness.light
        ? Colors.grey.shade800
        : Colors.grey.shade400;
    return Scaffold(
      body: widget.navigationShell,
      resizeToAvoidBottomInset: true,
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        elevation: 4,
        iconSize: 32,
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            // icon: Icon(Icons.home_outlined),
            icon: Image.asset(
              "assets/logos/homePage.png",
              color: unselectedColor,
              width: 24,
              height: 24,
            ),
            activeIcon: Image.asset(
              "assets/logos/homePage.png",
              color: selectedColor,
              width: 24,
              height: 24,
            ),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            // icon: Icon(Icons.task_outlined),
            icon: Image.asset(
              "assets/logos/taskPage.png",
              color: unselectedColor,
              width: 24,
              height: 24,
            ),
            activeIcon: Image.asset(
              "assets/logos/taskPage.png",
              color: selectedColor,
              width: 24,
              height: 24,
            ),
            label: 'Task',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              "assets/logos/employeePage.png",
              color: unselectedColor,
              width: 30,
              height: 30,
            ),
            activeIcon: Image.asset(
              "assets/logos/employeePage.png",
              color: selectedColor,
              width: 30,
              height: 30,
            ),
            label: 'Teams',
            // activeIcon:
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              "assets/logos/employeePage.png",
              color: unselectedColor,
              width: 30,
              height: 30,
            ),
            activeIcon: Image.asset(
              "assets/logos/employeePage.png",
              color: selectedColor,
              width: 30,
              height: 30,
            ),
            label: 'Employee',
            // activeIcon:
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              "assets/logos/profilePage.png",
              color: unselectedColor,
              width: 24,
              height: 24,
            ),
            activeIcon: Image.asset(
              "assets/logos/profilePage.png",
              color: selectedColor,
              width: 24,
              height: 24,
            ),
            label: 'Profile',
          ),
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
