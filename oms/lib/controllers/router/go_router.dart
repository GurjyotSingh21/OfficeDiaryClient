import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/controllers/services/auth_instance.dart';
import 'package:oms/controllers/services/profile_service.dart';
import 'package:oms/model/task_model.dart';
import 'package:oms/view/navigation_screen.dart';
import 'package:oms/view/pages/Emp_User/apply_leave_screen.dart';
import 'package:oms/view/pages/Emp_User/breakInOut.dart';
import 'package:oms/view/pages/Emp_User/emp_attendance.dart';
import 'package:oms/view/pages/Emp_User/emp_clock_out_screen.dart';
import 'package:oms/view/pages/Emp_User/emp_leaveScreen.dart';
import 'package:oms/view/pages/Emp_User/user_employee.dart' hide Task;
import 'package:oms/view/pages/SplashScreen/splash_screen.dart';
import 'package:oms/view/pages/auth/account_screen.dart';
import 'package:oms/view/pages/auth/first_password_reset_page.dart';
import 'package:oms/view/pages/auth/first_time_profile_setup.dart';
import 'package:oms/view/pages/employeeScreen/create_employee_screen.dart';
import 'package:oms/view/pages/homeScreen/break.dart';
import 'package:oms/view/pages/homeScreen/clockOut.dart';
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
import 'package:oms/view/pages/profileScreen/theme_selector_page.dart';
import 'package:oms/view/pages/taskScreen/add_task_screen.dart';
import 'package:oms/view/pages/taskScreen/task_daily_logs.dart';
import 'package:oms/view/pages/taskScreen/task_detail_screen.dart';
import 'package:oms/view/pages/taskScreen/task_screen.dart';
import 'package:oms/view/widgets/error_Screen.dart';
import 'package:oms/view/pages/employeeScreen/employee_screen.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthNotifier extends ChangeNotifier {
  static const String _tokenKey = 'jwt_token';
  static const String _roleKey = 'user_role';
  static const String _userProfileKey = 'user_profile';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  String? _token;
  bool _isLoggedIn = false;
  String? _userRole;
  Map<String, dynamic>? _user;
  bool initialized =
      false; //if want to revert to old splash logic remove this and fix redirect logic.

  bool get isLoggedIn => _isLoggedIn;
  String? get userRole => _userRole;
  Map<String, dynamic>? get user => _user;

  AuthNotifier() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _init();
    });
  }

  Future<void> _init() async {
    _token = await _storage.read(key: _tokenKey);
    _userRole = await _storage.read(key: _roleKey);

    if (_token != null) {
      _isLoggedIn = true;
      // Decode token and set user info
      final decoded = JwtDecoder.decode(_token!);
      print("Decoded token on init: $decoded");
      _user = {
        "id": decoded["id"],
        "name": decoded["name"],
        "email": decoded["email"],
        "role": decoded["role"],
        "phoneNumber": decoded["phoneNumber"],
        "permanentAddress": decoded["permanentAddress"],
        "currentAddress": decoded["currentAddress"],
      };

      // Load saved profile data
      final savedProfile = await _storage.read(key: _userProfileKey);
      if (savedProfile != null) {
        try {
          final profileData = jsonDecode(savedProfile) as Map<String, dynamic>;
          _user = {...?_user, ...profileData};
          print("Loaded saved profile: $_user");
        } catch (e) {
          print("Error loading saved profile: $e");
        }
      }

      await fetchUserProfile(); // auto fetch /auth/me
    } else {
      _isLoggedIn = false;
    }
    initialized =
        true; //if want to revert to old splash logic remove this and fix redirect logic.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }

  bool _resetRequired = false;
  bool _isProfileSetupDone = true;
  bool get resetRequired => _resetRequired;
  bool get isProfileSetupDone => _isProfileSetupDone;

  void setResetRequired(bool value) {
    _resetRequired = value;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }

  void setIsProfileSetupDone(bool value) {
    _isProfileSetupDone = value;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }

  /// Save login state immediately
  Future<void> setLogin(String token, String role) async {
    _token = token;
    _isLoggedIn = true;
    _userRole = role;

    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _roleKey, value: role);

    //Decode token and store user info immediately
    final decoded = JwtDecoder.decode(token);
    print("Decoded token: $decoded");
    _user = {
      "id": decoded["id"],
      "name": decoded["name"],
      "email": decoded["email"],
      "role": decoded["role"],
      "phoneNumber": decoded["phoneNumber"],
      "permanentAddress": decoded["permanentAddress"],
      "currentAddress": decoded["currentAddress"],
    };

    // still fetch profile in background (fills _user details)
    fetchUserProfile();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }

  Future<void> fetchUserProfile() async {
    if (_token == null) return;

    try {
      final profile = await ProfileService.getProfile();
      print("Fetch profile response: $profile");

      // Fix: Ensure flags are updated correctly even if empty strings are returned
      final phoneNumber =
          (profile["phoneNumber"] != null && profile["phoneNumber"].isNotEmpty)
          ? profile["phoneNumber"]
          : _user?["phoneNumber"];
      final permanentAddress =
          (profile["permanentAddress"] != null &&
              profile["permanentAddress"].isNotEmpty)
          ? profile["permanentAddress"]
          : _user?["permanentAddress"];
      final currentAddress =
          (profile["currentAddress"] != null &&
              profile["currentAddress"].isNotEmpty)
          ? profile["currentAddress"]
          : _user?["currentAddress"];
      final dateOfBirth =
          (profile["dateOfBirth"] != null && profile["dateOfBirth"].isNotEmpty)
          ? profile["dateOfBirth"]
          : _user?["dateOfBirth"];
      final dateOfJoining =
          (profile["dateOfJoining"] != null &&
              profile["dateOfJoining"].isNotEmpty)
          ? profile["dateOfJoining"]
          : _user?["dateOfJoining"];
      final profileCompleted =
          profile["profileCompleted"] == true ||
          _user?["profileCompleted"] == true;
      final phoneVerified =
          profile["phoneVerified"] == true || _user?["phoneVerified"] == true;

      _user = {
        ...?_user,
        "id": profile["id"] ?? _user?["id"],
        "name": profile["name"] ?? _user?["name"],
        "email": profile["email"] ?? _user?["email"],
        "role": profile["role"] ?? _user?["role"],
        "dateOfBirth": dateOfBirth,
        "dateOfJoining": dateOfJoining,
        "phoneNumber": phoneNumber,
        "permanentAddress": permanentAddress,
        "currentAddress": currentAddress,
        "profileCompleted": profileCompleted,
        "phoneVerified": phoneVerified,
        "profilePic": profile["profilepic"],
        "photoIdUrl": profile["photoidurl"],
      };

      _isProfileSetupDone = profile['profileCompleted'] == true;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });

      print("✅ User profile loaded: $_user");
    } catch (e) {
      print("❌ Failed to load profile: $e");
    }
  }

  String getToken() {
    return _token!;
  }

  void updateUser(Map<String, dynamic> newUser) {
    _user = {...?_user, ...newUser};
    _userRole = newUser['role'] ?? _userRole;

    if (newUser.containsKey('profileCompleted')) {
      _isProfileSetupDone = newUser['profileCompleted'];
    }

    // Save profile data to storage (include all fields for persistence)
    final profileToSave = Map<String, dynamic>.from(_user ?? {});
    profileToSave.removeWhere(
      (key, value) => value == null || (value is String && value.isEmpty),
    );
    _storage.write(key: _userProfileKey, value: jsonEncode(profileToSave));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }

  Future<bool> isAdmin() async {
    if (_userRole == 'admin') {
      return true;
    } else {
      return false;
    }
  }

  Future<void> logout() async {
    _token = null;
    _isLoggedIn = false;
    _user = null;
    _userRole = null;

    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _roleKey);
    await _storage.delete(key: _userProfileKey);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }
}

class AppGoRouter {
  static GoRouter get router => _goRouter;
  static AuthNotifier get authNotifier => _authNotifier;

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
      final role = _authNotifier.userRole;
      final resetRequired = _authNotifier.resetRequired;
      final profileSetup = _authNotifier.isProfileSetupDone;
      final initialized = _authNotifier.initialized;
      //final onSplash = state.uri.toString() == AppPath.splash; //Use this for old splash screen
      final currentPath = state.uri.toString();
      final isOnSplash = currentPath == AppPath.splash;
      final isOnLogin = currentPath == AppPath.auth;
      final isOnFirstReset = currentPath == AppPath.firstReset;
      final isOnProfileSetup = currentPath == AppPath.profileSetup;

      //if (onSplash) return null; //Use this for old splash screen
      // 1️⃣ Stay on splash until initialization is complete
      if (!initialized) return AppPath.splash;

      // 2️⃣ After initialization, leave splash
      if (isOnSplash) {
        if (!isLoggedIn) return AppPath.auth;
        return role == 'admin' ? AppPath.home : AppPath.empHome;
      }

      // 3️⃣ Force password reset flow
      if (resetRequired) {
        return isOnFirstReset ? null : AppPath.firstReset;
      }

      // 4️⃣ Handle not logged in → only allow login screen
      if (!isLoggedIn) {
        return isOnLogin ? null : AppPath.auth;
      }

      // 5️⃣ Handle profile setup enforcement (non-admin only)
      if (!profileSetup && role != 'admin') {
        return isOnProfileSetup ? null : AppPath.profileSetup;
      }

      // 6️⃣ If logged in but tries to access login, redirect to correct home
      if (isLoggedIn && isOnLogin) {
        return role == 'admin' ? AppPath.home : AppPath.empHome;
      }

      // 7️⃣ Role-based route enforcement
      if (role != 'admin' && currentPath.startsWith(AppPath.home)) {
        return AppPath.empHome;
      }
      if (role == 'admin' && currentPath.startsWith(AppPath.empHome)) {
        return AppPath.home;
      }

      // ✅ Otherwise allow navigation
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

      GoRoute(
        path: AppPath.firstReset,
        name: PathName.firstReset,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra as Map<String, String>?;
          return FirstPasswordResetPage(
            email: extra?['email'] ?? '',
            currentPassword: extra?['currentPassword'] ?? '',
          );
        },
      ),
      GoRoute(
        path: AppPath.profileSetup,
        name: PathName.profileSetup,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => FirstTimeProfileSetupScreen(),
      ),

      /// --- Main Navigation (Shell) ---
      StatefulShellRoute.indexedStack(
        parentNavigatorKey: _rootNavigatorKey,
        branches: [
          /// Admin/User Home Branch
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
                    path: AppPath.clockOut,
                    name: PathName.clockOut,
                    builder: (context, state) => const ClockOutPage(),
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

              GoRoute(
                path: AppPath.empHome,
                name: PathName.empHome,
                builder: (context, state) => const UserEmployeeScreen(),
                routes: [
                  GoRoute(
                    path: AppPath.empClockIn,
                    name: PathName.empClockIn,
                    builder: (context, state) =>
                        const EmployeeAttendanceScreen(),
                  ),
                  GoRoute(
                    path: AppPath.empClockOut,
                    name: PathName.empClockOut,
                    builder: (context, state) => const EmployeeClockOutScreen(),
                  ),
                  GoRoute(
                    path: AppPath.breakInOut,
                    name: PathName.breakInOut,
                    builder: (context, state) => const BreakInOutScreen(),
                  ),
                  GoRoute(
                    path: AppPath.empLeavePage,
                    name: PathName.empLeavePage,
                    builder: (context, state) => const EmpLeaveScreen(),
                    routes: [
                      GoRoute(
                        path: AppPath.empApplyLeaveForm,
                        name: PathName.empApplyLeaveForm,
                        builder: (context, state) => const ApplyLeaveScreen(),
                      ),
                    ],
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
                  GoRoute(
                    path: AppPath.dailyLogs,
                    name: PathName.dailyLogs,
                    builder: (context, state) => const DailyLogsScreen(),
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
                builder: (context, state) => const AccountScreen(),
                routes: [
                  GoRoute(
                    path: AppPath.settings,
                    name: PathName.settings,
                    builder: (context, state) => const SettingsPage(),
                    routes: [
                      GoRoute(
                        path: AppPath.selectTheme,
                        name: PathName.selectTheme,
                        builder: (context, state) {
                          final themeName = state.extra as String;
                          return ThemeSelectorPage(currentThemeName: themeName);
                        },
                      ),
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
                    builder: (context, state) => const MyAccountScreen(),
                    // {
                    //   final data = state.extra as Map<String, dynamic>?;

                    //   return MyAccountScreen(
                    //     name: data?['name'] ?? '',
                    //     role: data?['role'] ?? '',
                    //     dob: data?['dob'] ?? '',
                    //     image: data?['image'],
                    //   );
                    // },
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
