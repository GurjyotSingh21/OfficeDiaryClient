import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/controllers/services/auth_instance.dart';
import 'package:oms/model/task_model.dart';
import 'package:oms/view/navigation_screen.dart';
import 'package:oms/view/pages/SplashScreen/splash_screen.dart';
import 'package:oms/view/pages/auth/account_screen.dart';
import 'package:oms/view/pages/homeScreen/home_screen.dart';
import 'package:oms/view/pages/homeScreen/welcome.dart';
import 'package:oms/view/pages/taskScreen/task_detail_screen.dart';
import 'package:oms/view/pages/taskScreen/task_screen.dart';
import 'package:oms/view/widgets/error_Screen.dart';

class AppGoRouter {
  static GoRouter get router => _goRouter;
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorHomeKey = GlobalKey<NavigatorState>(
    debugLabel: 'home',
  );
  static final _shellNavigatorTaskKey = GlobalKey<NavigatorState>(
    debugLabel: 'task',
  );
  static final _shellNavigatorProfileKey = GlobalKey<NavigatorState>(
    debugLabel: 'profile',
  );

  static final GoRouter _goRouter = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppPath.splash,
    debugLogDiagnostics: true,

    routes: [
      GoRoute(
        path: AppPath.splash,
        name: PathName.splash,
        builder: (context, state) {
          return const SplashScreen();
        },
      ),
      GoRoute(
        path: AppPath.auth,
        name: PathName.auth,
        builder: (context, state) {
          return const AuthInstance();
        },
      ),
      StatefulShellRoute.indexedStack(
        branches: [
          // StatefulShellBranch(
          //   navigatorKey: _rootNavigatorKey,
          //   routes: [
          //     GoRoute(path: AppPath.splash,name: PathName.splash,builder: (context, state) {
          //       return const SplashScreen();

          //     },)
          //   ]),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorHomeKey,
            routes: [
              GoRoute(
                path: AppPath.home,
                name: PathName.home,
                builder: (context, state) {
                  return const HomeScreen();
                },
                routes: [
                  GoRoute(
                    path: AppPath.welcome,
                    name: PathName.welcome,
                    builder: (context, state) {
                      return const WelcomeScreen();
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorTaskKey,
            routes: [
              GoRoute(
                path: AppPath.task,
                name: PathName.task,
                builder: (context, state) {
                  return const TaskScreen();
                },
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
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorProfileKey,
            routes: [
              GoRoute(
                path: AppPath.profile,
                name: PathName.profile,
                builder: (context, state) {
                  return const AccountScreen();
                },
              ),
            ],
          ),
        ],
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state, navigationShell) {
          return MainNavigationScreen(navigationShell: navigationShell);
        },
      ),
    ],
    errorBuilder: (context, state) => const ErrorScreen(),
  );
}
