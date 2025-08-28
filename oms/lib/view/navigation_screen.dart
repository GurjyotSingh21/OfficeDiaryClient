import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key,  this.navigationShell});
  final StatefulNavigationShell? navigationShell;
  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  void _goBranch(int index) {
    widget.navigationShell!.goBranch(
      index,
      // A common pattern when using bottom navigation bars is to support
      // navigating to the initial location when tapping the item that is
      // already active. This example demonstrates how to support this behavior,
      // using the initialLocation parameter of goBranch.
      initialLocation: index == widget.navigationShell!.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Image.asset("assets/logos/oms_logo.png"),
        title: const Text('OMS',style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold,letterSpacing: sqrt1_2),),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_outlined,size: 27,),
            onPressed: () {},
          ),
        ],
      ),

      body: widget.navigationShell,
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.task),
            label: 'Task',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.man),
            label: 'Profile',
          ),
       
        ],
        currentIndex: widget.navigationShell!.currentIndex,
        selectedItemColor: Colors.amber[800],
        unselectedItemColor: Colors.grey.shade400,
        onTap: (index) {
          _goBranch(index);
        },
      ),
    );
  }
}