import 'package:flutter/material.dart';
import 'package:oms/view/pages/auth/login_screen.dart';
import 'fluid_card.dart';
import 'fluid_carosuel.dart';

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
      body: FluidCarousel(
        children: <Widget>[
          FluidCard(
            step: 1,
            color: 'Red',
            altColor: Color(0xFF4259B2),
            title: "Welcome to \n PrimeDesk!",
            subtitle:
                "Make Smart Decisions! Set clear timelines\nfor projects & celebrate your achievements!",
          ),
          FluidCard(
            step: 2,
            color: 'Yellow',
            altColor: Color(0xFF904E93),
            title: "Manage Stress Effectively",
            subtitle:
                "Stay Balanced! Track your workload &\nmaintain a healthy stress level with ease.",
          ),
          FluidCard(
            step: 3,
            color: 'Blue',
            altColor: Color(0xFFFFB138),
            title: "You\'re All Set",
            subtitle:
                "Please login to Continue to manage tasks,\nteams, & workflows in one place.",
            login: true,
          ),
        ],
      ),
    );
  }
}
