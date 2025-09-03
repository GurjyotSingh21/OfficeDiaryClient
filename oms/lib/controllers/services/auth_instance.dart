import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/view/pages/auth/login_screen.dart';
import 'package:oms/view/pages/welcome_screen/homepage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthInstance extends StatelessWidget {
  const AuthInstance({super.key});

  @override
  Widget build(BuildContext context) {
    final session = Supabase.instance.client.auth.currentSession;

    if (session != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go(AppPath.home);
      });
      return const SizedBox.shrink();
    } else {
      return const Showcase(title: "OMS",);
    }
  }
}
