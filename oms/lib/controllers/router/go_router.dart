// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:oms/controllers/router/router.dart';
// import 'package:oms/controllers/services/auth_instance.dart';
// import 'package:oms/model/task_model.dart';
// import 'package:oms/view/navigation_screen.dart';
// import 'package:oms/view/pages/SplashScreen/splash_screen.dart';
// import 'package:oms/view/pages/auth/account_screen.dart';
// import 'package:oms/view/pages/homeScreen/home_screen.dart';
// import 'package:oms/view/pages/homeScreen/welcome.dart';
// import 'package:oms/view/pages/taskScreen/task_detail_screen.dart';
// import 'package:oms/view/pages/taskScreen/task_screen.dart';
// import 'package:oms/view/widgets/error_Screen.dart';

// class AppGoRouter {
//   static GoRouter get router => _goRouter;
//   static final _rootNavigatorKey = GlobalKey<NavigatorState>();
//   static final _shellNavigatorHomeKey = GlobalKey<NavigatorState>(
//     debugLabel: 'home',
//   );
//   static final _shellNavigatorTaskKey = GlobalKey<NavigatorState>(
//     debugLabel: 'task',
//   );
//   static final _shellNavigatorProfileKey = GlobalKey<NavigatorState>(
//     debugLabel: 'profile',
//   );

//   static final GoRouter _goRouter = GoRouter(
//     navigatorKey: _rootNavigatorKey,
//     initialLocation: AppPath.splash,
//     debugLogDiagnostics: true,

//     routes: [
//       GoRoute(
//         path: AppPath.splash,
//         name: PathName.splash,
//         builder: (context, state) {
//           return const SplashScreen();
//         },
//       ),
//       GoRoute(
//         path: AppPath.auth,
//         name: PathName.auth,
//         builder: (context, state) {
//           return const AuthInstance();
//         },
//       ),
//       StatefulShellRoute.indexedStack(
//         branches: [
//           // StatefulShellBranch(
//           //   navigatorKey: _rootNavigatorKey,
//           //   routes: [
//           //     GoRoute(path: AppPath.splash,name: PathName.splash,builder: (context, state) {
//           //       return const SplashScreen();

//           //     },)
//           //   ]),
//           StatefulShellBranch(
//             navigatorKey: _shellNavigatorHomeKey,
//             routes: [
//               GoRoute(
//                 path: AppPath.home,
//                 name: PathName.home,
//                 builder: (context, state) {
//                   return const HomeScreen();
//                 },
//                 routes: [
//                   GoRoute(
//                     path: AppPath.welcome,
//                     name: PathName.welcome,
//                     builder: (context, state) {
//                       return const WelcomeScreen();
//                     },
//                   ),
//                 ],
//               ),
//             ],
//           ),
//           StatefulShellBranch(
//             navigatorKey: _shellNavigatorTaskKey,
//             routes: [
//               GoRoute(
//                 path: AppPath.task,
//                 name: PathName.task,
//                 builder: (context, state) {
//                   return const TaskScreen();
//                 },
//                 routes: [
//                   GoRoute(
//                     path: AppPath.taskDetail,
//                     name: PathName.taskDetail,
//                     builder: (context, state) {
//                       final tasks = state.extra as List<Task>?;
//                       if (tasks != null) {
//                         return TaskDetailScreen(tasks: tasks);
//                       } else {
//                         return const Center(child: Text("No Tasks Assigned"));
//                       }
//                     },
//                   ),
//                 ],
//               ),
//             ],
//           ),
//           StatefulShellBranch(
//             navigatorKey: _shellNavigatorProfileKey,
//             routes: [
//               GoRoute(
//                 path: AppPath.profile,
//                 name: PathName.profile,
//                 builder: (context, state) {
//                   return const AccountScreen();
//                 },
//               ),
//             ],
//           ),
//         ],
//         parentNavigatorKey: _rootNavigatorKey,
//         builder: (context, state, navigationShell) {
//           return MainNavigationScreen(navigationShell: navigationShell);
//         },
//       ),
//     ],
//     errorBuilder: (context, state) => const ErrorScreen(),
//   );
// }

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/controllers/services/auth_instance.dart';
import 'package:oms/model/task_model.dart';
import 'package:oms/view/navigation_screen.dart';
import 'package:oms/view/pages/SplashScreen/splash_screen.dart';
import 'package:oms/view/pages/auth/account_screen.dart';
import 'package:oms/view/pages/employeeScreen/create_employee_screen.dart';
import 'package:oms/view/pages/homeScreen/home_screen.dart';
import 'package:oms/view/pages/homeScreen/clockIn.dart';
import 'package:oms/view/pages/homeScreen/notClockedIn.dart';
import 'package:oms/view/pages/homeScreen/leave.dart';
import 'package:oms/view/pages/homeScreen/welcome.dart';
import 'package:oms/view/pages/profileScreen/my_account_screen.dart';
import 'package:oms/view/pages/profileScreen/settings_screen.dart';
import 'package:oms/view/pages/taskScreen/add_task_screen.dart';
import 'package:oms/view/pages/taskScreen/task_detail_screen.dart';
import 'package:oms/view/pages/taskScreen/task_screen.dart';
import 'package:oms/view/widgets/error_Screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:oms/view/pages/employeeScreen/employee_screen.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<AuthState> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) {
      notifyListeners();
    });
  }
  late final StreamSubscription<AuthState> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class AppGoRouter {
  static GoRouter get router => _goRouter;

  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorHomeKey = GlobalKey<NavigatorState>(
    debugLabel: 'home',
  );
  static final _shellNavigatorTaskKey = GlobalKey<NavigatorState>(
    debugLabel: 'task',
  );
  static final _shellNavigatorEmployeeKey = GlobalKey<NavigatorState>(
    debugLabel: 'employee',
  );
  static final _shellNavigatorProfileKey = GlobalKey<NavigatorState>(
    debugLabel: 'profile',
  );

  static final GoRouter _goRouter = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppPath.splash,
    debugLogDiagnostics: true,

    /// 👇 Make router rebuild when auth state changes
    refreshListenable: GoRouterRefreshStream(
      Supabase.instance.client.auth.onAuthStateChange,
    ),

    /// 👇 Control access
    redirect: (context, state) {
      final user = Supabase.instance.client.auth.currentUser;
      final loggingIn = state.uri.toString() == AppPath.auth;
      final onSplash = state.uri.toString() == AppPath.splash;

      // 👇 If on splash, let SplashScreen decide what to do
      if (onSplash) return null;

      if (user == null) {
        // User not logged in → force login
        return loggingIn ? null : AppPath.auth;
      }

      if (user != null && loggingIn) {
        // Already logged in → send to home
        return AppPath.home;
      }

      return null;
    },

    routes: [
      /// --- Splash ---
      GoRoute(
        path: AppPath.splash,
        name: PathName.splash,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SplashScreen(),
      ),

      /// --- Auth / Login ---
      GoRoute(
        path: AppPath.auth,
        name: PathName.auth,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AuthInstance(),
      ),

      /// --- Main Navigation (Shell) ---
      StatefulShellRoute.indexedStack(
        parentNavigatorKey: _rootNavigatorKey,
        branches: [
          /// Home Branch
          StatefulShellBranch(
            navigatorKey: _shellNavigatorHomeKey,
            routes: [
              GoRoute(
                path: AppPath.home,
                name: PathName.home,
                builder: (context, state) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: AppPath.welcome,
                    name: PathName.welcome,
                    builder: (context, state) => const WelcomeScreen(),
                  ),
                  GoRoute(
                    path: AppPath.notClockedIn,
                    name: PathName.notClockedIn,
                    builder: (context, state) => const NotClockedInPage(),
                  ),
                  GoRoute(
                    path: AppPath.clockIn,
                    name: PathName.clockIn,
                    builder: (context, state) => const ClockInPage(),
                  ),
                  GoRoute(
                    path: AppPath.leave,
                    name: PathName.leave,
                    builder: (context, state) => const LeavePage(),
                  ),
                ],
              ),
            ],
          ),

          /// Task Branch
          StatefulShellBranch(
            navigatorKey: _shellNavigatorTaskKey,
            routes: [
              GoRoute(
                path: AppPath.task,
                name: PathName.task,
                builder: (context, state) => const TaskScreen(),
                routes: [
                  GoRoute(
                    path: AppPath.taskDetail,
                    name: PathName.taskDetail,
                    builder: (context, state) {
                      final tasks = state.extra as List<Task>?;
                      if (tasks != null) {
                        return TaskDetailScreen(tasks: tasks);
                      } else {
                        return const Center(child: Text("No Tasks Assigned"));
                      }
                    },
                  ),
                  GoRoute(
                    path: AppPath.addTask,
                    name: PathName.addTask,
                    builder: (context, state) => const AddTaskScreen(),
                  ),
                ],
              ),
            ],
          ),

          ///Employee Branch
          StatefulShellBranch(
            navigatorKey: _shellNavigatorEmployeeKey,
            routes: [
              GoRoute(
                path: AppPath.employee,
                name: PathName.employee,
                builder: (context, state) => const EmployeeScreen(),
                routes: [
                  GoRoute(
                    path: AppPath.createEmployee,
                    name: PathName.createEmployee,
                    builder: (context, state) => const CreateEmployeeScreen(),
                  ),
                ],
              ),
            ],
          ),

          /// Profile Branch
          StatefulShellBranch(
            navigatorKey: _shellNavigatorProfileKey,
            routes: [
              GoRoute(
                path: AppPath.profile,
                name: PathName.profile,
                builder: (context, state) {
                  final data = state.extra as Map<String, dynamic>?;

                  return AccountScreen(
                    name: data?['name'] ?? 'Guest User',
                    role: data?['role'] ?? '',
                    dob: data?['dob'] ?? '',
                    image: data?['image'],
                  );
                },
                routes: [
                  GoRoute(
                    path: AppPath.settings,
                    name: PathName.settings,
                    builder: (context, state) {
                      final onThemeChanged =
                          state.extra as ValueChanged<ThemeMode>;
                      return SettingsPage(onThemeChanged: onThemeChanged);
                    },
                  ),
                  GoRoute(
                    path: AppPath.myAccount,
                    name: PathName.myAccount,
                    builder: (context, state) {
                      final data = state.extra as Map<String, dynamic>?;

                      return MyAccountScreen(
                        name: data?['name'] ?? '',
                        role: data?['role'] ?? '',
                        dob: data?['dob'] ?? '',
                        image: data?['image'],
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
        builder: (context, state, navigationShell) {
          return MainNavigationScreen(navigationShell: navigationShell);
        },
      ),
    ],

    /// --- Error Screen ---
    errorBuilder: (context, state) => const ErrorScreen(),
  );
}
