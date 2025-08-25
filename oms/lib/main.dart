import 'package:flutter/material.dart';
import 'package:oms/controllers/services/auth_instance.dart';
import 'package:oms/view/pages/SplashScreen/splash_screen.dart';
import 'package:oms/view/pages/auth/login_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();  
  
  await Supabase.initialize(anonKey: anonKey, url: url);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home:SplashScreen()
    );
  }
}
