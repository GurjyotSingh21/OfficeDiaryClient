import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:oms/blocs/overtime_details/overtime_details_bloc.dart';
import 'package:oms/blocs/team_creation/team_creation_bloc.dart';
import 'package:oms/blocs/team_details/team_details_bloc.dart';
import 'package:oms/blocs/teams_overview_list/teams_overview_list_bloc.dart';
import 'package:oms/blocs/theme/theme_bloc.dart';
import 'package:oms/blocs/attendance/attendance_bloc.dart';
import 'package:oms/blocs/attendance_homescreen/attendance_homescreen_bloc.dart';
import 'package:oms/blocs/overtime/overtime_bloc.dart';
import 'package:oms/blocs/break/break_bloc.dart';
import 'package:oms/blocs/leave/leave_bloc.dart';
import 'package:oms/blocs/profile_setup/profile_setup_bloc.dart';
import 'package:oms/blocs/attendance_details/attendance_details_bloc.dart';
import 'package:oms/blocs/task/task_bloc.dart';
import 'package:oms/controllers/services/auth_instance.dart';
import 'package:oms/controllers/services/team_service.dart';
import 'package:oms/view/pages/SplashScreen/splash_screen.dart';
import 'blocs/employee/employee_bloc.dart';
import 'blocs/create_employee/create_employee_bloc.dart';
import 'package:oms/blocs/task_form/task_form_bloc.dart';
import 'package:oms/blocs/employee_name_cache/employee_name_cache_bloc.dart';
import 'package:oms/controllers/services/employee_list_service.dart';
import 'package:oms/controllers/services/attendance_service.dart';
import 'package:oms/controllers/services/overtime_service.dart';
import 'package:oms/controllers/services/break_service.dart';
import 'package:oms/controllers/router/go_router.dart';
import 'package:oms/themes/theme.dart';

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

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => AuthBloc()..add(AuthInit()),
        ),
        BlocProvider<ThemeBloc>(create: (context) => ThemeBloc()),
        BlocProvider<AttendanceBloc>(
          create: (context) =>
              AttendanceBloc(attendanceService: AttendanceService()),
        ),
        BlocProvider<AttendanceHomescreenBloc>(
          create: (context) =>
              AttendanceHomescreenBloc(attendanceService: AttendanceService()),
        ),
        BlocProvider<BreakBloc>(
          create: (context) => BreakBloc(breakService: BreakService()),
        ),
        BlocProvider<LeaveBloc>(create: (context) => LeaveBloc()),
        BlocProvider<AttendanceDetailBloc>(
          create: (context) =>
              AttendanceDetailBloc(service: AttendanceService()),
        ),
        BlocProvider<ProfileSetupBloc>(
          create: (context) =>
              ProfileSetupBloc(authBloc: context.read<AuthBloc>()),
        ),
        // BlocProvider<TaskBloc>(
        //   create: (context) {
        //     return TaskBloc(authBloc: context.read<AuthBloc>())
        //       ..add(FetchTasksEvent());
        //   },
        // ),
        BlocProvider<EmployeeNameCacheBloc>(
          create: (context) =>
              EmployeeNameCacheBloc(employeeService: EmployeeListService()),
        ),
        BlocProvider<TaskFormBloc>(
          create: (context) => TaskFormBloc()..add(LoadEmployeesEvent()),
        ),
        BlocProvider<EmployeeBloc>(
          create: (context) =>
              EmployeeBloc(employeeService: EmployeeListService()),
        ),
        BlocProvider<CreateEmployeeBloc>(
          create: (context) =>
              CreateEmployeeBloc(storage: const FlutterSecureStorage()),
        ),
        BlocProvider<OvertimeDetailBloc>(
          create: (context) => OvertimeDetailBloc(service: OvertimeService()),
        ),
        BlocProvider<OvertimeBloc>(
          create: (context) => OvertimeBloc(service: OvertimeService()),
        ),
        BlocProvider<TeamsOverviewListBloc>(
          create: (context) => TeamsOverviewListBloc(authBloc: AuthBloc()),
        ),
        BlocProvider<TeamCreationBloc>(
          create: (context) => TeamCreationBloc(TeamService()),
        ),
        BlocProvider<TeamDetailsBloc>(
          create: (context) => TeamDetailsBloc(TeamService()),
        ),
      ],
      // child: Builder(
      //   builder: (context) {
      //     final role = context.read<AuthBloc>().state.userRole ?? '';
      //     _router ??= AppGoRouter.getRouter(context.read<AuthBloc>(), role);

      //     return BlocBuilder<ThemeBloc, ThemeState>(
      //       builder: (context, themeState) {
      //         ThemeMode themeMode = ThemeMode.system;
      //         if (themeState is ThemeLoaded) {
      //           themeMode = themeState.themeMode;
      //         }

      //         return MaterialApp.router(
      //           title: 'OMS',
      //           debugShowCheckedModeBanner: false,
      //           theme: AppTheme.lightTheme,
      //           darkTheme: AppTheme.darkTheme,
      //           themeMode: themeMode,
      //           routerConfig: _router,
      //         );
      //       },
      //     );
      //   },
      // ),
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, authState) {
          if (authState is AuthLoading || authState is AuthInitial) {
            return const MaterialApp(
              home: SplashScreen(),
              debugShowCheckedModeBanner: false,
            );
          }

          if (authState is Authenticated) {
            final role = authState.userRole!;
            // print("MAIN DART ROLE: $role");
            if (_lastRole != role) {
              _lastRole = role;
              _router = AppGoRouter.getRouter(context.read<AuthBloc>(), role);
            }

            return BlocBuilder<ThemeBloc, ThemeState>(
              builder: (context, themeState) {
                ThemeMode themeMode = ThemeMode.system;
                if (themeState is ThemeLoaded) {
                  themeMode = themeState.themeMode;
                }

                return MaterialApp.router(
                  title: 'OMS',
                  debugShowCheckedModeBanner: false,
                  theme: AppTheme.lightTheme,
                  darkTheme: AppTheme.darkTheme,
                  themeMode: themeMode,
                  routerConfig: _router,
                );
              },
            );
          }

          return MaterialApp(
            home: AuthInstance(),
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
          );
        },
      ),
    );
  }
}
