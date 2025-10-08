import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:oms/blocs/theme/theme_bloc.dart';
import 'package:oms/controllers/router/go_router.dart';
import 'package:oms/themes/theme.dart';
import 'package:flutter/services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(create: (context) => AuthBloc()),
        BlocProvider<ThemeBloc>(create: (context) => ThemeBloc()),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          final authBloc = context.read<AuthBloc>();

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
            routerConfig: AppGoRouter.getRouter(authBloc),
          );
        },
      ),
    );
  }
}
