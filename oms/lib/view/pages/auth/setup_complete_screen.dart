import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../controllers/router/router.dart';

class SetupCompleteScreen extends StatefulWidget {
  const SetupCompleteScreen({super.key});

  @override
  State<SetupCompleteScreen> createState() => _SetupCompleteScreenState();
}

class _SetupCompleteScreenState extends State<SetupCompleteScreen> {
  @override
  void initState() {
    super.initState();

    // wait 1.5 seconds before redirecting
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        context.go(AppPath.empHome);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 20),
            Text(
              "Setting up your profile…",
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
