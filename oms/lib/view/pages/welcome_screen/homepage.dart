import 'package:flutter/material.dart';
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
            title: "Welcome to Your \nSmart Workplace",
            subtitle: "Manage tasks, book resources, and collaborate with your team, all in one intelligent platform.",
          ),
          FluidCard(
            color: 'Yellow',
            altColor: Color(0xFF904E93),
            title: "Effortless Task & \nProject Tracking",
            subtitle: "Assign duties, set deadlines, and monitor progress in real-time to keep every project on track.",
          ),
          FluidCard(
            color: 'Blue',
            altColor: Color(0xFFFFB138),
            title: "Stay Connected & \n In Sync",
            subtitle: "Receive instant announcements, book meeting rooms, and never miss an important update. Your productive day starts here.",
            login: true,
          ),
        ],
      ),
    );
  }
}