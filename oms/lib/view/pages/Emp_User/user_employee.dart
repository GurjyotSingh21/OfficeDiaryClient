import 'package:flutter/material.dart';
import 'package:oms/view/pages/Emp_User/emp_clock_in_screen.dart';

class UserEmployeeScreen extends StatelessWidget {
  const UserEmployeeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     appBar: AppBar(
        // leading: Image.asset("assets/logos/welcome_logo.png"),
        title: Text(
          'PrimeDesk',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              Icons.notifications_none_outlined,
              size: 27,
              color:
                  Theme.of(context).appBarTheme.foregroundColor ??
                  Theme.of(context).iconTheme.color,
            ),
            onPressed: () {},
          ),
        ],
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // User Profile Section
            Row(
              children: [
                const CircleAvatar(
                  radius: 35,
                  backgroundImage: NetworkImage(
                      'https://placehold.co/100x100/EFEFEF/AAAAAA&text=TD'), // Placeholder image
                ),
                const SizedBox(width: 15),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tonald Drump',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Junior Full Stack Developer',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.blueAccent,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 40),
            // Action Buttons Grid
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                childAspectRatio: 1.2,
                children: [
                  _buildActionButton('Clock in', Colors.green, Colors.green,onTap: (){
                    // Handle Clock in action
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const EmployeeClockInScreen()));
                  }),
                  _buildActionButton('Break', Colors.orange, Colors.orange),
                  _buildActionButton('Leave', Colors.red, Colors.red),
                  _buildActionButton('Clock-out', Colors.purple, Colors.purple),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper widget to build the action buttons
  Widget _buildActionButton(String title, Color borderColor, Color textColor,{VoidCallback? onTap}) {
    return GestureDetector(
      onTap: () {
        // Handle button tap
        onTap?.call();
        print('$title tapped');
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: borderColor.withOpacity(0.7),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              color: textColor,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
