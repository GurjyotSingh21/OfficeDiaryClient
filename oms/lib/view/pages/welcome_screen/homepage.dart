import 'package:flutter/material.dart';
import 'package:oms/view/pages/auth/login_screen.dart';
import 'fluid_card.dart';
// import 'fluid_carousel.dart';
import 'fluid_carosuel.dart';

// NOTE: Agr apko ye onboarding screen use krni hain to ap nechy text ko change kr skty hain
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
            color: 'Red',
            altColor: Color(0xFF4259B2),
            title: "Welcome to \n PrimeDesk!",
            subtitle: "Make Smart Decisions! Set clear timelines for projects and celebrate your achievements!",
          ),
          FluidCard(
            color: 'Yellow',
            altColor: Color(0xFF904E93),
            title: "Manage Stress Effectively",
            subtitle: "Stay Balanced! Track your workload and maintain a healthy stress level with ease.",
          ),
          FluidCard(
            color: 'Blue',
            altColor: Color(0xFFFFB138),
            title: "You are All Set",
            subtitle: "Please Login to Continue and manage tasks, teams, and workflows in one place.",
            login: true,
          ),
        ],
      ),
    );
  }
}