// import 'package:flutter/material.dart';
// import 'package:oms/controllers/router/go_router.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
// import 'package:oms/themes/theme.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Supabase.initialize(
//     anonKey:
//         "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhjZXFodmxhdGxqbWptZmN5a3F5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTYxMTAwNjksImV4cCI6MjA3MTY4NjA2OX0.KT3e6gTzqO3C2MuBfNGxxc-CWCCTbBvHCcVTYHyr45M",
//     url: "https://xceqhvlatljmjmfcykqy.supabase.co",
//   );
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   // This widget is the root of your application.
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp.router(
//       title: 'Flutter Demo',
//       debugShowCheckedModeBanner: false,
//       theme: AppTheme.lightTheme,
//       darkTheme: AppTheme.darkTheme,
//       themeMode: ThemeMode.system,
//       routerConfig: AppGoRouter.router,
//       // home:SplashScreen()
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:oms/controllers/router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:oms/themes/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    anonKey:
        "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhjZXFodmxhdGxqbWptZmN5a3F5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTYxMTAwNjksImV4cCI6MjA3MTY4NjA2OX0.KT3e6gTzqO3C2MuBfNGxxc-CWCCTbBvHCcVTYHyr45M",
    url: "https://xceqhvlatljmjmfcykqy.supabase.co",
  );

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  // Load saved theme preference
  final prefs = await SharedPreferences.getInstance();
  final savedThemeIndex = prefs.getInt('themeMode') ?? 0; // 0 = system

  runApp(MyApp(initialThemeMode: ThemeMode.values[savedThemeIndex]));
}

class MyApp extends StatefulWidget {
  final ThemeMode initialThemeMode;
  const MyApp({super.key, required this.initialThemeMode});

  static _MyAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<_MyAppState>();

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late ThemeMode _themeMode;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.initialThemeMode;
  }

  void changeTheme(ThemeMode newMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('themeMode', ThemeMode.values.indexOf(newMode));

    setState(() {
      _themeMode = newMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      routerConfig: AppGoRouter.router,
    );
  }
}
