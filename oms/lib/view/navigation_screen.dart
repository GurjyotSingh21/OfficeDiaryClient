// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:oms/blocs/auth/auth_bloc.dart';
// import 'package:oms/controllers/router/router.dart';
// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';

// class MainNavigationScreen extends StatefulWidget {
//   const MainNavigationScreen({super.key, this.navigationShell, this.role});
//   final StatefulNavigationShell? navigationShell;
//   final String? role;
//   @override
//   State<MainNavigationScreen> createState() => _MainNavigationScreenState();
// }

// class _MainNavigationScreenState extends State<MainNavigationScreen> {
//   @override
//   void initState() {
//     super.initState();
//     // _redirectToRoleHome();
//   }

//   // void _redirectToRoleHome() {
//   //   if (widget.role == 'admin') {
//   //     context.go(AppPath.home);
//   //   } else {
//   //     context.go(AppPath.empHome);
//   //   }
//   // }

//   void _goBranch(int index) {
//     final role = context.read<AuthBloc>().state.userRole;
//     // print("Navigation Role: $role");
//     if (index == 0) {
//       if (role == 'admin') {
//         context.go(AppPath.home);
//       } else {
//         context.go(AppPath.empHome);
//       }
//     } else {
//       widget.navigationShell!.goBranch(
//         index,
//         initialLocation: index == widget.navigationShell!.currentIndex,
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final role = context.read<AuthBloc>().state.userRole;
//     final Color selectedColor = Theme.of(context).colorScheme.primary;
//     final Color unselectedColor =
//         Theme.of(context).brightness == Brightness.light
//         ? Colors.grey.shade800
//         : Colors.grey.shade400;
//     return Scaffold(
//       body: widget.navigationShell,
//       resizeToAvoidBottomInset: true,
//       bottomNavigationBar: BottomNavigationBar(
//         type: BottomNavigationBarType.fixed,
//         elevation: 4,
//         iconSize: 32,
//         items: <BottomNavigationBarItem>[
//           BottomNavigationBarItem(
//             // icon: Icon(Icons.home_outlined),
//             icon: Image.asset(
//               "assets/logos/homePage.png",
//               color: unselectedColor,
//               width: 24,
//               height: 24,
//             ),
//             activeIcon: Image.asset(
//               "assets/logos/homePage.png",
//               color: selectedColor,
//               width: 24,
//               height: 24,
//             ),
//             label: 'Home',
//           ),
//           BottomNavigationBarItem(
//             // icon: Icon(Icons.task_outlined),
//             icon: Image.asset(
//               "assets/logos/taskPage.png",
//               color: unselectedColor,
//               width: 24,
//               height: 24,
//             ),
//             activeIcon: Image.asset(
//               "assets/logos/taskPage.png",
//               color: selectedColor,
//               width: 24,
//               height: 24,
//             ),
//             label: 'Projects',
//           ),
//           BottomNavigationBarItem(
//             icon: Image.asset(
//               "assets/logos/employeePage.png",
//               color: unselectedColor,
//               width: 30,
//               height: 30,
//             ),
//             activeIcon: Image.asset(
//               "assets/logos/employeePage.png",
//               color: selectedColor,
//               width: 30,
//               height: 30,
//             ),
//             label: 'Teams',
//             // activeIcon:
//           ),
//           if (role != 'admin')
//             BottomNavigationBarItem(
//               icon: Image.asset(
//                 "assets/logos/employeePage.png",
//                 color: unselectedColor,
//                 width: 30,
//                 height: 30,
//               ),
//               activeIcon: Image.asset(
//                 "assets/logos/employeePage.png",
//                 color: selectedColor,
//                 width: 30,
//                 height: 30,
//               ),
//               label: 'Employees',
//               // activeIcon:
//             ),
//           BottomNavigationBarItem(
//             icon: Image.asset(
//               "assets/logos/profilePage.png",
//               color: unselectedColor,
//               width: 24,
//               height: 24,
//             ),
//             activeIcon: Image.asset(
//               "assets/logos/profilePage.png",
//               color: selectedColor,
//               width: 24,
//               height: 24,
//             ),
//             label: 'Profile',
//           ),
//         ],
//         currentIndex: widget.navigationShell!.currentIndex,
//         selectedItemColor: Theme.of(context).colorScheme.primary,
//         unselectedItemColor: Theme.of(context).brightness == Brightness.light
//             ? Colors.grey.shade800
//             : Colors.grey.shade400,
//         onTap: (index) => _goBranch(index),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:oms/controllers/router/router.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key, this.navigationShell, this.role});
  final StatefulNavigationShell? navigationShell;
  final String? role;

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late final String role;

  @override
  void initState() {
    super.initState();
    role = widget.role ?? context.read<AuthBloc>().state.userRole!;
  }

  void _goBranch(int tappedIndex) {
    // Map tapped index to actual branch index based on role
    final indexMap = <int, int>{
      0: 0, // Home
      1: 1, // Projects
      2: 2, // Teams
      if (role == 'admin' ||
          role == 'ceo' ||
          role == 'product manager' ||
          role == 'general manager')
        3: 3, // Employees
      if (role == 'admin' ||
          role == 'ceo' ||
          role == 'product manager' ||
          role == 'general manager')
        4: 4
      else
        3: 3, // Profile
    };

    final branchIndex = indexMap[tappedIndex];
    if (branchIndex == null) return;

    if (branchIndex == 0) {
      if (role == 'admin' ||
          role == 'ceo' ||
          role == 'product manager' ||
          role == 'general manager') {
        context.go(AppPath.home);
      } else {
        context.go(AppPath.empHome);
      }
    } else {
      widget.navigationShell!.goBranch(
        branchIndex,
        initialLocation: branchIndex == widget.navigationShell!.currentIndex,
      );
    }
  }

  List<BottomNavigationBarItem> _buildNavItems(
    Color selectedColor,
    Color unselectedColor,
  ) {
    return [
      BottomNavigationBarItem(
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
        label: 'Projects',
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
      ),
      if (role == 'admin' ||
          role == 'ceo' ||
          role == 'product manager' ||
          role == 'general manager')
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
          label: 'Employees',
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
    ];
  }

  @override
  Widget build(BuildContext context) {
    final selectedColor = Theme.of(context).colorScheme.primary;
    final unselectedColor = Theme.of(context).brightness == Brightness.light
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
        selectedItemColor: selectedColor,
        unselectedItemColor: unselectedColor,
        onTap: _goBranch,
      ),
    );
  }
}
