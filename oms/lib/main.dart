import 'package:flutter/material.dart';
import 'package:oms/controllers/router/go_router.dart';
import 'package:oms/controllers/services/auth_instance.dart';
import 'package:oms/view/pages/SplashScreen/splash_screen.dart';
import 'package:oms/view/pages/auth/login_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();  
  await Supabase.initialize(anonKey:"eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhjZXFodmxhdGxqbWptZmN5a3F5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTYxMTAwNjksImV4cCI6MjA3MTY4NjA2OX0.KT3e6gTzqO3C2MuBfNGxxc-CWCCTbBvHCcVTYHyr45M" ,url: "https://xceqhvlatljmjmfcykqy.supabase.co");
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      routerConfig: AppGoRouter.router,
      // home:SplashScreen()
    );
  }
}
