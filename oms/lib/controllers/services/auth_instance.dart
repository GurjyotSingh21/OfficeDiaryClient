import 'package:flutter/widgets.dart';
import 'package:oms/view/pages/auth/account_screen.dart';
import 'package:oms/view/pages/auth/login_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthInstance extends StatelessWidget {
  const AuthInstance({super.key});

  @override
  Widget build(BuildContext context) {
    final session = Supabase.instance.client.auth.currentSession;

    if (session != null) {
      return const AccountScreen();   // already logged in
    } else {
      return const LoginScreen();  // needs login
    }
  }
}
