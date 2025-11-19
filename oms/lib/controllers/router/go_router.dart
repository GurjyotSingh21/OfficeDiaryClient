import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:od_office_diary/view/pages/auth/setup_complete_screen.dart';
import 'package:od_office_diary/view/pages/empMeeting/emp_create_meeting.dart';
import 'package:od_office_diary/view/pages/empMeeting/emp_in_meet.dart';
import 'package:od_office_diary/view/pages/empMeeting/emp_join_meeting.dart';
import 'package:od_office_diary/view/pages/empMeeting/emp_meeting_screen.dart';
import '/controllers/router/router.dart';
import '/controllers/services/auth_instance.dart';
import '/controllers/services/profile_service.dart';
import '/model/task_model.dart';
import '/view/navigation_screen.dart';
import '/view/pages/Emp_User/apply_leave_screen.dart';
import '/view/pages/Emp_User/breakInOut.dart';
import '/view/pages/Emp_User/emp_attendance.dart';
import '/view/pages/Emp_User/emp_leaveScreen.dart';
import '/view/pages/Emp_User/emp_overtime.dart';
import '/view/pages/Emp_User/user_employee.dart';
import '/view/pages/SplashScreen/splash_screen.dart';
import '/view/pages/TeamScreen/team_creation_screen.dart';
import '/view/pages/auth/account_screen.dart';
import '/view/pages/auth/first_password_reset_page.dart';
import '/view/pages/auth/first_time_profile_setup.dart';
import '/view/pages/auth/forgot_password_screen.dart';
import '/view/pages/employeeScreen/create_employee_screen.dart';
import '/view/pages/homeScreen/break.dart';
import '/view/pages/homeScreen/clockOut.dart';
import '/view/pages/homeScreen/home_screen.dart';
import '/view/pages/homeScreen/clockIn.dart';
import '/view/pages/homeScreen/notClockedIn.dart';
import '/view/pages/homeScreen/leave.dart';
import '/view/pages/homeScreen/offlineTime.dart';
import '/view/pages/homeScreen/overtimeIn.dart';
import '/view/pages/homeScreen/overtimeOut.dart';
import '/view/pages/homeScreen/welcome.dart';
import '/view/pages/meeting/create_meeting.dart';
import '/view/pages/meeting/in_meet_screen.dart';
import '/view/pages/meeting/join_meeting.dart';
import '/view/pages/meeting/meeting_screen.dart';
import '/view/pages/profileScreen/about_screen.dart';
import '/view/pages/profileScreen/help_and_support_screen.dart';
import '/view/pages/profileScreen/my_account_screen.dart';
import '/view/pages/profileScreen/notification_page.dart';
import '/view/pages/profileScreen/password_reset_page.dart';
import '/view/pages/profileScreen/settings_screen.dart';
import '/view/pages/profileScreen/theme_selector_page.dart';
import '/view/pages/projectScreen/create_project_screen.dart';
import '/view/pages/projectScreen/project_overview_list_screen.dart';
import '/view/pages/taskScreen/add_task_screen.dart';
import '/view/pages/taskScreen/task_screen_wrapper.dart';
import '/view/pages/taskScreen/task_daily_logs.dart';
import '/view/pages/taskScreen/task_detail_screen.dart';
import '/view/pages/taskScreen/task_screen.dart';
import '/view/pages/teamScreen/team_details_screen.dart';
import '/view/pages/teamScreen/teams_overview_list_screen.dart';
import '/view/widgets/error_Screen.dart';
import '/view/pages/employeeScreen/employee_screen.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '/blocs/auth/auth_bloc.dart';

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
  String? get userId => _user?["id"]?.toString();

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
      debugPrint("Decoded token on init: $decoded");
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
          debugPrint("Loaded saved profile: $_user");
        } catch (e) {
          debugPrint("Error loading saved profile: $e");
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
    debugPrint("Decoded token: $decoded");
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
      debugPrint("Fetch profile response: $profile");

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

      debugPrint("✅ User profile loaded: $_user");
    } catch (e) {
      debugPrint("❌ Failed to load profile: $e");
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
  static GoRouter getRouter(AuthBloc authBloc, [String? role]) => GoRouter(
    navigatorKey: _rootNavigatorKey,

    initialLocation: AppPath.splash,
    debugLogDiagnostics: true,

    refreshListenable: AuthListenable(authBloc),

    redirect: (context, state) {
      final authState = authBloc.state;
      final currentPath = state.uri.toString();
      final isOnSplash = currentPath == AppPath.splash;
      final isOnLogin = currentPath == AppPath.auth;
      final isOnFirstReset = currentPath == AppPath.firstReset;
      final isOnProfileSetup = currentPath == AppPath.profileSetup;
      debugPrint("Redirect: ${authState.runtimeType}, path: $currentPath");
      if (authState is AuthInitial) {
        return AppPath.splash;
      }

      if (authState is Unauthenticated) {
        final isOnForgotPassword = currentPath == AppPath.forgotPassword;
        return (isOnLogin || isOnForgotPassword) ? null : AppPath.auth;
      }

      if (authState is ForgotPasswordLoading ||
          authState is ForgotPasswordIdentifierSent ||
          authState is ForgotPasswordOtpVerified ||
          authState is ForgotPasswordResetSuccess) {
        return null;
      }

      if (authState is Authenticated) {
        final isLoggedIn = authState.isLoggedIn;
        final role = authState.userRole;
        final resetRequired = authState.resetRequired;
        final isSetupDone = authState.isProfileSetupDone;
        final isOnSetupComplete = currentPath == '/setupComplete';

        if (isOnSplash) {
          if (!isLoggedIn) return AppPath.auth;
          return role == 'admin' ? AppPath.home : AppPath.empHome;
        }

        if (resetRequired) {
          return isOnFirstReset ? null : AppPath.firstReset;
        }

        //Profile setup required for non-admin
        if (role != 'admin') {
          if (!isSetupDone) {
            debugPrint("Redirect → profileSetup required. path=$currentPath");
            if (isOnProfileSetup || isOnSetupComplete) return null;
            return AppPath.profileSetup;
          }
          if (isOnProfileSetup) {
            debugPrint("Redirect → profileSetup Done. path=$currentPath");
            return AppPath.empHome;
          }
        }

        if (isLoggedIn && isOnLogin) {
          return role == 'admin' ? AppPath.home : AppPath.empHome;
        }

        if (role != 'admin' && currentPath.startsWith(AppPath.home)) {
          return AppPath.empHome;
        }

        if (role == 'admin' && currentPath.startsWith(AppPath.empHome)) {
          return AppPath.home;
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppPath.splash,
        name: PathName.splash,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppPath.auth,
        name: PathName.auth,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AuthInstance(),
      ),
      GoRoute(
        path: AppPath.forgotPassword,
        name: PathName.forgotPassword,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ForgotPasswordScreen(),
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
        path: '/setupComplete',
        name: 'setupComplete',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const SetupCompleteScreen(),
      ),

      GoRoute(
        path: AppPath.profileSetup,
        name: PathName.profileSetup,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => FirstTimeProfileSetupScreen(),
      ),
      StatefulShellRoute.indexedStack(
        parentNavigatorKey: _rootNavigatorKey,
        branches: [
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
                    path: AppPath.offlineTime,
                    name: PathName.offlineTime,
                    builder: (context, state) => const OfflineTimePage(),
                  ),
                  GoRoute(
                    path: AppPath.overtimeIn,
                    name: PathName.overtimeIn,
                    builder: (context, state) => const OvertimeInPage(),
                  ),
                  GoRoute(
                    path: AppPath.overtimeOut,
                    name: PathName.overtimeOut,
                    builder: (context, state) => const OvertimeOutPage(),
                  ),
                  GoRoute(
                    path: AppPath.meeting,
                    name: PathName.meeting,
                    builder: (context, state) => const MeetingScreen(),
                    routes: [
                      GoRoute(
                        path: 'join',
                        name: PathName.joinMeeting,
                        builder: (context, state) => const JoinMeeting(),
                      ),
                      GoRoute(
                        path: 'create',
                        name: PathName.createMeeting,
                        builder: (context, state) => const CreateMeeting(),
                      ),
                      GoRoute(
                        path:
                            '${AppPath.inMeet}/:meetingId/:userId/:displayName',
                        name: PathName.inMeet,
                        builder: (context, state) {
                          final meetingId =
                              state.pathParameters['meetingId'] ?? '';
                          final userId = state.pathParameters['userId'] ?? '';
                          final displayName =
                              state.pathParameters['displayName'] ?? '';

                          return InMeetScreen(
                            meetingId: meetingId,
                            userId: userId,
                            displayName: displayName,
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
              GoRoute(
                path: AppPath.empHome,
                name: PathName.empHome,
                builder: (context, state) => const UserEmployeeScreen(),
                routes: [
                  GoRoute(
                    path: AppPath.empAttendance,
                    name: PathName.empAttendance,
                    builder: (context, state) =>
                        const EmployeeAttendanceScreen(),
                  ),
                  GoRoute(
                    path: AppPath.empOvertime,
                    name: PathName.empOvertime,
                    builder: (context, state) => const EmployeeOvertimeScreen(),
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
                  GoRoute(
                    path: AppPath.empMeeting,
                    name: PathName.empMeeting,
                    builder: (context, state) => const EmpMeetingScreen(),
                    routes: [
                      GoRoute(
                        path: 'empJoin',
                        name: PathName.empJoinMeeting,
                        builder: (context, state) => const EmpJoinMeeting(),
                      ),
                      GoRoute(
                        path: 'empCreate',
                        name: PathName.empCreateMeeting,
                        builder: (context, state) => const EmpCreateMeeting(),
                      ),
                      GoRoute(
                        path:
                            '${AppPath.empInMeet}/:meetingId/:userId/:displayName',
                        name: PathName.empInMeet,
                        builder: (context, state) {
                          final meetingId =
                              state.pathParameters['meetingId'] ?? '';
                          final userId = state.pathParameters['userId'] ?? '';
                          final displayName =
                              state.pathParameters['displayName'] ?? '';

                          return EmpInMeetScreen(
                            meetingId: meetingId,
                            userId: userId,
                            displayName: displayName,
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorProjectKey,
            routes: [
              GoRoute(
                path: AppPath.project,
                name: PathName.project,
                builder: (context, state) {
                  final token = context.read<AuthBloc>().getToken();
                  final userRole = context.read<AuthBloc>().state.userRole;

                  if (token == null || userRole == null) {
                    return const Scaffold(
                      body: Center(child: Text("Missing auth data")),
                    );
                  }

                  return ProjectOverviewListScreen(
                    token: token,
                    userRole: userRole,
                  );
                },
                routes: [
                  GoRoute(
                    path: '${AppPath.createProject}/:createdBy',
                    name: PathName.createProject,
                    builder: (context, state) {
                      final createdBy = state.pathParameters['createdBy']!;
                      return ProjectCreationScreen(createdBy: createdBy);
                    },
                  ),

                  GoRoute(
                    path: '/project/task/:projectId/:projectName/:teamId',
                    name: PathName.task,
                    builder: (context, state) {
                      final projectId = state.pathParameters['projectId']!;
                      final projectName = state.pathParameters['projectName']!;
                      final teamId = state.pathParameters['teamId']!;
                      return TaskScreenWrapper(
                        projectId: projectId,
                        projectName: projectName,
                        teamId: teamId,
                      );
                    },
                    routes: [
                      GoRoute(
                        path: AppPath.taskDetail,
                        name: PathName.taskDetail,
                        builder: (context, state) {
                          final tasks = state.extra as List<TaskModel>?;
                          if (tasks != null) {
                            return TaskDetailScreen(tasks: tasks);
                          } else {
                            return const Center(
                              child: Text("No Tasks Assigned"),
                            );
                          }
                        },
                      ),
                      GoRoute(
                        path: '/addTask',
                        name: PathName.addTask,
                        builder: (context, state) {
                          final projectId = state.pathParameters['projectId']!;
                          final projectName =
                              state.pathParameters['projectName']!;
                          final teamId = state.pathParameters['teamId']!;
                          return AddTaskScreen(
                            projectId: projectId,
                            teamId: teamId,
                            projectName: projectName,
                          );
                        },
                      ),
                      GoRoute(
                        path: AppPath.dailyLogs,
                        name: PathName.dailyLogs,
                        builder: (context, state) {
                          final projectId = state.pathParameters['projectId']!;
                          final projectName =
                              state.pathParameters['projectName']!;
                          return DailyLogsScreen(
                            projectId: projectId,
                            projectName: projectName,
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorTeamsKey,
            routes: [
              GoRoute(
                path: AppPath.teams,
                name: PathName.teams,
                builder: (context, state) => const TeamsOverviewListScreen(),
                routes: [
                  GoRoute(
                    path: AppPath.createTeam,
                    name: PathName.createTeam,
                    builder: (context, state) => const TeamCreationScreen(),
                  ),
                  GoRoute(
                    path: '${AppPath.teamDetails}/:teamId',
                    name: PathName.teamDetails,
                    builder: (context, state) {
                      final teamId = state.pathParameters['teamId']!;
                      return TeamDetailsScreen(teamId: teamId);
                    },
                  ),
                ],
              ),
            ],
          ),
          if (role == 'admin' ||
              role == 'ceo' ||
              role == 'product manager' ||
              role == 'general manager') ...[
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
          ],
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
                  ),
                  GoRoute(
                    path: AppPath.helpSupport,
                    name: PathName.helpSupport,
                    builder: (context, state) => const HelpAndSupportScreen(),
                  ),
                  GoRoute(
                    path: AppPath.about,
                    name: PathName.about,
                    builder: (context, state) => const AboutOfficeDiaryScreen(),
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

    errorBuilder: (context, state) => const ErrorScreen(),
  );

  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorHomeKey = GlobalKey<NavigatorState>(
    debugLabel: 'home',
  );
  static final _shellNavigatorProjectKey = GlobalKey<NavigatorState>(
    debugLabel: 'project',
  );
  static final _shellNavigatorTeamsKey = GlobalKey<NavigatorState>(
    debugLabel: 'teams',
  );
  static final _shellNavigatorEmployeeKey = GlobalKey<NavigatorState>(
    debugLabel: 'employee',
  );
  static final _shellNavigatorProfileKey = GlobalKey<NavigatorState>(
    debugLabel: 'profile',
  );
}

/// 👇 Listenable wrapper for AuthBloc
class AuthListenable extends ChangeNotifier {
  final AuthBloc bloc;
  AuthListenable(this.bloc) {
    bloc.stream.listen((_) {
      Future.microtask(() => notifyListeners());
    });
  }
}
