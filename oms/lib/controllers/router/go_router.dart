import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/controllers/services/auth_instance.dart';
import 'package:oms/model/task_model.dart';
import 'package:oms/view/navigation_screen.dart';
import 'package:oms/view/pages/Emp_User/user_employee.dart';
import 'package:oms/view/pages/SplashScreen/splash_screen.dart';
import 'package:oms/view/pages/auth/account_screen.dart';
import 'package:oms/view/pages/auth/login_screen.dart';
import 'package:oms/view/pages/employeeScreen/create_employee_screen.dart';
import 'package:oms/view/pages/homeScreen/break.dart';
import 'package:oms/view/pages/homeScreen/home_screen.dart';
import 'package:oms/view/pages/homeScreen/clockIn.dart';
import 'package:oms/view/pages/homeScreen/notClockedIn.dart';
import 'package:oms/view/pages/homeScreen/leave.dart';
import 'package:oms/view/pages/homeScreen/overtime.dart';
import 'package:oms/view/pages/homeScreen/welcome.dart';
import 'package:oms/view/pages/profileScreen/about_screen.dart';
import 'package:oms/view/pages/profileScreen/help_and_support_screen.dart';
import 'package:oms/view/pages/profileScreen/my_account_screen.dart';
import 'package:oms/view/pages/profileScreen/notification_page.dart';
import 'package:oms/view/pages/profileScreen/password_reset_page.dart';
import 'package:oms/view/pages/profileScreen/settings_screen.dart';
import 'package:oms/view/pages/taskScreen/add_task_screen.dart';
import 'package:oms/view/pages/taskScreen/task_detail_screen.dart';
import 'package:oms/view/pages/taskScreen/task_screen.dart';
import 'package:oms/view/widgets/error_Screen.dart';
import 'package:oms/view/pages/employeeScreen/employee_screen.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthNotifier extends ChangeNotifier {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  bool _isLoggedIn = false;
  String? _userRole;
  bool get isLoggedIn => _isLoggedIn;
  String? get userRole => _userRole;

  AuthNotifier() {
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final token = await _storage.read(key: 'jwt_token');
    final role = await _storage.read(key: 'user_role');

    _isLoggedIn = token != null;
    _userRole = role;
    notifyListeners();
  }

  void updateLoginStatus(bool loggedIn, String role) async {
    _isLoggedIn = loggedIn;
    _userRole = role;
    await _storage.write(key: 'user_role', value: role);
    notifyListeners();
  }
}

class AppGoRouter {
  static GoRouter get router => _goRouter;
  static AuthNotifier get authNotifier => _authNotifier;

  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorHomeKey = GlobalKey<NavigatorState>(
    debugLabel: _authNotifier.userRole == 'admin' ? 'home' : 'empHome',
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

  static final AuthNotifier _authNotifier = AuthNotifier();

  static final GoRouter _goRouter = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppPath.splash,
    debugLogDiagnostics: true,

    /// 👇 Make router rebuild when auth state changes
    refreshListenable: _authNotifier,

    /// 👇 Control access
    redirect: (context, state) {
      final isLoggedIn = _authNotifier.isLoggedIn;
      //final role = _authNotifier.userRole;
      final loggingIn = state.uri.toString() == AppPath.auth;
      final onSplash = state.uri.toString() == AppPath.splash;

      // 👇 If on splash, let SplashScreen decide what to do
      if (onSplash) return null;

      if (!isLoggedIn) {
        // User not logged in → force login
        return loggingIn ? null : AppPath.auth;
      }

      if (isLoggedIn && loggingIn) {
        // if (role == 'admin')
        // {
        return AppPath.home; // Already logged in → send to home
        // } else {
        //   return AppPath.empHome;
        // }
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
          /// Admin Home Branch
          StatefulShellBranch(
            navigatorKey: _shellNavigatorHomeKey,
            routes: [
              //if (_authNotifier.userRole == 'admin') ...[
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
                  GoRoute(
                    path: AppPath.breakTime,
                    name: PathName.breakTime,
                    builder: (context, state) => const BreakPage(),
                  ),
                  GoRoute(
                    path: AppPath.overtime,
                    name: PathName.overtime,
                    builder: (context, state) => const OvertimePage(),
                  ),
                ],
              ),
              // ] else ...[
              //   GoRoute(
              //     path: AppPath.empHome,
              //     name: PathName.empHome,
              //     builder: (context, state) => const UserEmployeeScreen(),
              //   ),
              // ],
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
                    routes: [
                      GoRoute(
                        path: AppPath.resetPassword,
                        name: PathName.resetPassword,
                        builder: (context, state) => const PasswordResetPage(),
                      ),
                      GoRoute(
                        path: AppPath.notification,
                        name: PathName.notification,
                        builder: (context, state) =>
                            const NotificationPreferencesScreen(),
                      ),
                    ],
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
                  GoRoute(
                    path: AppPath.helpSupport,
                    name: PathName.helpSupport,
                    builder: (context, state) => const HelpAndSupportScreen(),
                  ),
                  GoRoute(
                    path: AppPath.about,
                    name: PathName.about,
                    builder: (context, state) => const AboutPrimeDeskScreen(),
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
