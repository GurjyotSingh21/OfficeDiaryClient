import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/model/statusCard.dart';
import 'package:oms/view/pages/Emp_User/user_employee.dart';
import 'package:oms/view/pages/homeScreen/employee_graph.dart';
import 'package:oms/view/pages/homeScreen/hoursWorkedCard.dart';
import 'package:oms/view/widgets/status_card.dart';
import 'package:oms/themes/theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final statusColors = Theme.of(context).extension<StatusColors>()!;

    final List<StatusCardData> statusCards = [
      StatusCardData(
        title: 'Not Clocked In',
        count: 5,
        color: statusColors.notClockedIn,
        userImageUrls: [
          'https://play-lh.googleusercontent.com/RagJ2nxqi-CTjLz7-c5ql7YEuGBJHRdYnfM-guPhc5tMcjhbFn19YSppbQsr1cqzDw',
          'https://w0.peakpx.com/wallpaper/888/778/HD-wallpaper-handsome-anime-boy-h%C5%8Dtar%C5%8D-oreki-handsome-boy-anime.jpg',
          'https://i.pinimg.com/736x/63/4f/58/634f581931b49fd08029d8edeedf3676.jpg',
          'https://i.pinimg.com/736x/60/67/bb/6067bb057f1632fc1def109b3fc4e6d4.jpg',
          'https://i.pinimg.com/564x/b6/d6/41/b6d641d39de5e4a0da13f70f6bc7b10c.jpg',
        ],
      ),
      StatusCardData(
        title: 'Clocked In',
        count: 5,
        color: statusColors.clockIn,
        userImageUrls: [
          'https://play-lh.googleusercontent.com/RagJ2nxqi-CTjLz7-c5ql7YEuGBJHRdYnfM-guPhc5tMcjhbFn19YSppbQsr1cqzDw',
          'https://w0.peakpx.com/wallpaper/888/778/HD-wallpaper-handsome-anime-boy-h%C5%8Dtar%C5%8D-oreki-handsome-boy-anime.jpg',
          'https://i.pinimg.com/736x/63/4f/58/634f581931b49fd08029d8edeedf3676.jpg',
          'https://i.pinimg.com/736x/60/67/bb/6067bb057f1632fc1def109b3fc4e6d4.jpg',
          'https://i.pinimg.com/564x/b6/d6/41/b6d641d39de5e4a0da13f70f6bc7b10c.jpg',
        ],
      ),
      StatusCardData(
        title: 'Leave',
        count: 3,
        color: statusColors.leave,
        userImageUrls: [
          'https://i.pinimg.com/736x/63/4f/58/634f581931b49fd08029d8edeedf3676.jpg',
          'https://i.pinimg.com/736x/60/67/bb/6067bb057f1632fc1def109b3fc4e6d4.jpg',
          'https://i.pinimg.com/564x/b6/d6/41/b6d641d39de5e4a0da13f70f6bc7b10c.jpg',
        ],
      ),
      StatusCardData(
        title: 'Break',
        count: 2,
        color: statusColors.breakTime,
        userImageUrls: [
          'https://i.pinimg.com/736x/60/67/bb/6067bb057f1632fc1def109b3fc4e6d4.jpg',
          'https://i.pinimg.com/564x/b6/d6/41/b6d641d39de5e4a0da13f70f6bc7b10c.jpg',
        ],
      ),
      StatusCardData(
        title: 'After Break',
        count: 2,
        color: statusColors.afterBreak,
        userImageUrls: [
          'https://play-lh.googleusercontent.com/RagJ2nxqi-CTjLz7-c5ql7YEuGBJHRdYnfM-guPhc5tMcjhbFn19YSppbQsr1cqzDw',
          'https://w0.peakpx.com/wallpaper/888/778/HD-wallpaper-handsome-anime-boy-h%C5%8Dtar%C5%8D-oreki-handsome-boy-anime.jpg',
        ],
      ),
      StatusCardData(
        title: 'Clocked Out',
        count: 1,
        color: statusColors.clockOut,
        userImageUrls: [
          'https://play-lh.googleusercontent.com/RagJ2nxqi-CTjLz7-c5ql7YEuGBJHRdYnfM-guPhc5tMcjhbFn19YSppbQsr1cqzDw',
        ],
      ),
      StatusCardData(
        title: 'Overtime In',
        count: 3,
        color: statusColors.overtimeIn,
        userImageUrls: [
          'https://play-lh.googleusercontent.com/RagJ2nxqi-CTjLz7-c5ql7YEuGBJHRdYnfM-guPhc5tMcjhbFn19YSppbQsr1cqzDw',
          'https://w0.peakpx.com/wallpaper/888/778/HD-wallpaper-handsome-anime-boy-h%C5%8Dtar%C5%8D-oreki-handsome-boy-anime.jpg',
          'https://w0.peakpx.com/wallpaper/888/778/HD-wallpaper-handsome-anime-boy-h%C5%8Dtar%C5%8D-oreki-handsome-boy-anime.jpg',
        ],
      ),
      StatusCardData(
        title: 'Overtime Out',
        count: 0,
        color: statusColors.overtimeOut,
        userImageUrls: [],
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        leading: Image.asset("assets/logos/welcome_logo.png"),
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
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16.0,
                  crossAxisSpacing: 16.0,
                  childAspectRatio: 1.3,
                ),
                itemCount: statusCards.length,
                itemBuilder: (context, index) {
                  final cardData = statusCards[index];

                  return GestureDetector(
                    onTap: () {
                      // Navigate based on card title or index
                      switch (cardData.title) {
                        case "Not Clocked In":
                          context.goNamed(AppPath.notClockedIn);
                          break;
                        case "Clocked In":
                          context.goNamed(AppPath.clockIn);
                          break;
                        case "Clocked Out":
                          context.goNamed(AppPath.clockOut);
                          break;
                        case "Leave":
                          context.goNamed(AppPath.leave);
                          break;
                        case "Break":
                          context.goNamed(AppPath.breakTime);
                        case "Overtime In":
                          context.goNamed(AppPath.overtime);
                        // Add more cases as needed
                        default:
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Page not implemented yet"),
                            ),
                          );
                      }
                    },
                    child: StatusCard(
                      title: cardData.title,
                      count: cardData.count,
                      color: cardData.color,
                      userImageUrls: cardData.userImageUrls,
                    ),
                  );
                },
              ),

              // GridView.builder(
              //   shrinkWrap: true,
              //   physics: const NeverScrollableScrollPhysics(),
              //   gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              //     crossAxisCount: 2,
              //     mainAxisSpacing: 16.0,
              //     crossAxisSpacing: 16.0,
              //     childAspectRatio: 1.3,
              //   ),
              //   itemCount: statusCards.length,
              //   itemBuilder: (context, index) {
              //     final cardData = statusCards[index];
              //     return StatusCard(
              //       title: cardData.title,
              //       count: cardData.count,
              //       color: cardData.color,
              //       userImageUrls: cardData.userImageUrls,
              //     );
              //   },
              // ),
              const SizedBox(height: 16),
              const EmployeeGraph(),
              const SizedBox(height: 16),
              HoursWorkedCard(),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  // context.goNamed(UserEmployeeScreen.routeName);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const UserEmployeeScreen(),
                    ),
                  );
                },
                child: const Text("Go to User Employee Screen"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
