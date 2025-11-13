import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:od_office_diary/blocs/create_meeting/create_meeting_bloc.dart';
import 'package:od_office_diary/blocs/in_meet/in_meet_bloc.dart';
import 'package:od_office_diary/blocs/join_meeting/join_meeting_bloc.dart';
import '/blocs/auth/auth_bloc.dart';
import '/blocs/overtime_details/overtime_details_bloc.dart';
import '/blocs/team_creation/team_creation_bloc.dart';
import '/blocs/team_details/team_details_bloc.dart';
import '/blocs/teams_overview_list/teams_overview_list_bloc.dart';
import '/blocs/theme/theme_bloc.dart';
import '/blocs/attendance/attendance_bloc.dart';
import '/blocs/attendance_homescreen/attendance_homescreen_bloc.dart';
import '/blocs/overtime/overtime_bloc.dart';
import '/blocs/break/break_bloc.dart';
import '/blocs/leave/leave_bloc.dart';
import '/blocs/profile_setup/profile_setup_bloc.dart';
import '/blocs/attendance_details/attendance_details_bloc.dart';
import '/blocs/task/task_bloc.dart';
import '/controllers/services/auth_instance.dart';
import '/controllers/services/team_service.dart';
import '/view/pages/SplashScreen/splash_screen.dart';
import 'blocs/employee/employee_bloc.dart';
import 'blocs/create_employee/create_employee_bloc.dart';
import '/blocs/task_form/task_form_bloc.dart';
import '/blocs/employee_name_cache/employee_name_cache_bloc.dart';
import '/controllers/services/employee_list_service.dart';
import '/controllers/services/attendance_service.dart';
import '/controllers/services/overtime_service.dart';
import '/controllers/services/break_service.dart';
import '/controllers/services/meeting_service.dart';
import '/controllers/router/go_router.dart';
import '/themes/theme.dart';

void main() async {
  if (kReleaseMode) {
    debugPrint = (String? message, {int? wrapWidth}) {};
  }
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  dynamic _router;
  String? _lastRole;
  final meetingService = MeetingService();

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => AuthBloc()..add(AuthInit()),
        ),
        BlocProvider<ThemeBloc>(create: (context) => ThemeBloc()),
        BlocProvider<AttendanceBloc>(
          lazy: true,
          create: (context) =>
              AttendanceBloc(attendanceService: AttendanceService()),
        ),
        BlocProvider<AttendanceHomescreenBloc>(
          create: (context) =>
              AttendanceHomescreenBloc(attendanceService: AttendanceService()),
        ),
        BlocProvider<BreakBloc>(
          lazy: true,
          create: (context) => BreakBloc(breakService: BreakService()),
        ),
        BlocProvider<LeaveBloc>(lazy: true, create: (context) => LeaveBloc()),
        BlocProvider<AttendanceDetailBloc>(
          lazy: true,
          create: (context) =>
              AttendanceDetailBloc(service: AttendanceService()),
        ),
        BlocProvider<ProfileSetupBloc>(
          create: (context) =>
              ProfileSetupBloc(authBloc: context.read<AuthBloc>()),
        ),
        BlocProvider<TaskBloc>(
          lazy: true,
          create: (context) {
            return TaskBloc(authBloc: context.read<AuthBloc>())
              ..add(FetchTasksEvent(projectId: ''));
          },
        ),
        BlocProvider<EmployeeNameCacheBloc>(
          lazy: true,
          create: (context) =>
              EmployeeNameCacheBloc(employeeService: EmployeeListService()),
        ),
        BlocProvider<TaskFormBloc>(
          lazy: true,
          create: (context) => TaskFormBloc()..add(LoadEmployeesEvent(0)),
        ),
        BlocProvider<EmployeeBloc>(
          lazy: true,
          create: (context) =>
              EmployeeBloc(employeeService: EmployeeListService()),
        ),
        BlocProvider<CreateEmployeeBloc>(
          lazy: true,
          create: (context) =>
              CreateEmployeeBloc(storage: const FlutterSecureStorage()),
        ),
        BlocProvider<OvertimeDetailBloc>(
          lazy: true,
          create: (context) => OvertimeDetailBloc(service: OvertimeService()),
        ),
        BlocProvider<OvertimeBloc>(
          lazy: true,
          create: (context) => OvertimeBloc(service: OvertimeService()),
        ),
        BlocProvider<TeamsOverviewListBloc>(
          lazy: true,
          create: (context) => TeamsOverviewListBloc(authBloc: AuthBloc()),
        ),
        BlocProvider<TeamCreationBloc>(
          lazy: true,
          create: (context) => TeamCreationBloc(TeamService()),
        ),
        BlocProvider<TeamDetailsBloc>(
          lazy: true,
          create: (context) => TeamDetailsBloc(TeamService()),
        ),
        BlocProvider<CreateMeetingBloc>(
          lazy: true,
          create: (context) => CreateMeetingBloc(meetingService),
        ),

        BlocProvider<JoinMeetingBloc>(
          lazy: true,
          create: (context) => JoinMeetingBloc(meetingService),
        ),

        // BlocProvider<InMeetBloc>(
        //   lazy: true,
        //   create: (context) => InMeetBloc(meetingService),
        // ),
      ],
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, authState) {
          // Initialize theme
          return BlocBuilder<ThemeBloc, ThemeState>(
            builder: (context, themeState) {
              ThemeMode themeMode = ThemeMode.system;
              if (themeState is ThemeLoaded) {
                themeMode = themeState.themeMode;
              }

              // ✅ Authenticated user
              if (authState is Authenticated) {
                final role = authState.userRole ?? 'employee';

                // Rebuild router *only* if role has changed
                if (_router == null || _lastRole != role) {
                  _lastRole = role;
                  _router = AppGoRouter.getRouter(
                    context.read<AuthBloc>(),
                    role,
                  );
                }

                return MaterialApp.router(
                  title: 'Office Diary',
                  debugShowCheckedModeBanner: false,
                  theme: AppTheme.lightTheme,
                  darkTheme: AppTheme.darkTheme,
                  themeMode: themeMode,
                  routerConfig: _router!,
                );
              }

              // ✅ Not authenticated yet (login, forgot password, etc.)
              _router ??= AppGoRouter.getRouter(context.read<AuthBloc>());

              return MaterialApp.router(
                title: 'Office Diary',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: themeMode,
                routerConfig: _router!,
              );
            },
          );
        },
      ),
    );
  }
}
