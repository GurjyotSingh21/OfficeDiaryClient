import 'package:flutter/material.dart';
import 'fluid_card.dart';
import 'fluid_carosuel.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/view/pages/auth/login_screen.dart';

class Showcase extends StatefulWidget {
  const Showcase({super.key, required this.title});

  final String title;

  @override
  State<Showcase> createState() => _ShowcaseState();
}

class _ShowcaseState extends State<Showcase> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   backgroundColor: Colors.transparent,
      //   leading: Image.asset("assets/logos/oms_logo_dark.png"),
      //   actions: [
      //     TextButton.icon(
      //       icon: Icon(
      //         Icons.arrow_right_alt_rounded,
      //         size: 27,
      //         color: Colors.white,
      //       ),
      //       label: Text("Skip", style: TextStyle(color: Colors.white)),
      //       onPressed: () {
      //         Navigator.push(
      //           context,
      //           MaterialPageRoute(builder: (context) => LoginScreen()),
      //         );
      //       },
      //     ),
      //   ],
      // ),
      body: FluidCarousel(
        children: <Widget>[
          FluidCard(
            color: 'Red',
            altColor: Color(0xFF4259B2),
            title: "Welcome to PrimeDesk!",
            subtitle:
                "Make Smart Decisions! Set clear timelines for projects and celebrate your achievements!",
          ),
          FluidCard(
            color: 'Yellow',
            altColor: Color(0xFF904E93),
            title: "Navigate\nYour Work Journey\nEfficient & Easy",
            subtitle:
                "Increase your work management & career development radically",
          ),
          FluidCard(
            color: 'Blue',
            altColor: Color(0xFFFFB138),
            title: "You're all set",
            subtitle:
                "Please Login to continue and manage tasks, teams, and workflows in one place.",
            login: true,
          ),
        ],
      ),
    );
  }
}
