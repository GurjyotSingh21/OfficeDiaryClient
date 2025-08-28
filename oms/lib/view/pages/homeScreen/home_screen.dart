import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/model/statusCard.dart';
import 'package:oms/view/pages/homeScreen/employee_graph.dart';
import 'package:oms/view/pages/homeScreen/hoursWorkedCard.dart';
import 'package:oms/view/widgets/status_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
static final List<StatusCardData> _statusCards = [
    StatusCardData(
      title: 'Not clock in yet',
      count: 5,
      color: Colors.black,
      userImageUrls: [
        'https://play-lh.googleusercontent.com/RagJ2nxqi-CTjLz7-c5ql7YEuGBJHRdYnfM-guPhc5tMcjhbFn19YSppbQsr1cqzDw',
        'https://w0.peakpx.com/wallpaper/888/778/HD-wallpaper-handsome-anime-boy-h%C5%8Dtar%C5%8D-oreki-handsome-boy-anime.jpg',
        'https://i.pinimg.com/736x/63/4f/58/634f581931b49fd08029d8edeedf3676.jpg',
        'https://i.pinimg.com/736x/60/67/bb/6067bb057f1632fc1def109b3fc4e6d4.jpg',
        'https://i.pinimg.com/564x/b6/d6/41/b6d641d39de5e4a0da13f70f6bc7b10c.jpg',
      ],
    ),
    StatusCardData(
      title: 'Clock in',
      count: 5,
      color: Colors.green,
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
      color: Colors.red,
      userImageUrls: [
        'https://i.pinimg.com/736x/63/4f/58/634f581931b49fd08029d8edeedf3676.jpg',
        'https://i.pinimg.com/736x/60/67/bb/6067bb057f1632fc1def109b3fc4e6d4.jpg',
        'https://i.pinimg.com/564x/b6/d6/41/b6d641d39de5e4a0da13f70f6bc7b10c.jpg',
      ],
    ),
    StatusCardData(
      title: 'Break',
      count: 2,
      color: Colors.orange,
      userImageUrls: [
   'https://i.pinimg.com/736x/60/67/bb/6067bb057f1632fc1def109b3fc4e6d4.jpg',
        'https://i.pinimg.com/564x/b6/d6/41/b6d641d39de5e4a0da13f70f6bc7b10c.jpg',
      ],
    ),
    StatusCardData(
      title: 'After Break',
      count: 2,
      color: Colors.blue,
      userImageUrls: [
'https://play-lh.googleusercontent.com/RagJ2nxqi-CTjLz7-c5ql7YEuGBJHRdYnfM-guPhc5tMcjhbFn19YSppbQsr1cqzDw',
        'https://w0.peakpx.com/wallpaper/888/778/HD-wallpaper-handsome-anime-boy-h%C5%8Dtar%C5%8D-oreki-handsome-boy-anime.jpg',
      ],
    ),
    StatusCardData(
      title: 'Clock Out',
      count: 1,
      color: Colors.purple,
      userImageUrls: [
        'https://play-lh.googleusercontent.com/RagJ2nxqi-CTjLz7-c5ql7YEuGBJHRdYnfM-guPhc5tMcjhbFn19YSppbQsr1cqzDw',
        
      ],
    ),
    StatusCardData(
      title: 'Overtime In',
      count: 3,
      color: Colors.teal,
      userImageUrls: [
       'https://play-lh.googleusercontent.com/RagJ2nxqi-CTjLz7-c5ql7YEuGBJHRdYnfM-guPhc5tMcjhbFn19YSppbQsr1cqzDw',
        'https://w0.peakpx.com/wallpaper/888/778/HD-wallpaper-handsome-anime-boy-h%C5%8Dtar%C5%8D-oreki-handsome-boy-anime.jpg',
        'https://w0.peakpx.com/wallpaper/888/778/HD-wallpaper-handsome-anime-boy-h%C5%8Dtar%C5%8D-oreki-handsome-boy-anime.jpg',

      ],
    ),
    StatusCardData(
      title: 'Overtime Out',
      count: 0,
      color: Colors.indigo,
      userImageUrls: [],
    ),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
    
      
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
                itemCount: _statusCards.length,
                itemBuilder: (context, index) {
                  final cardData = _statusCards[index];
                  return StatusCard(
                    title: cardData.title,
                    count: cardData.count,
                    color: cardData.color,
                    userImageUrls: cardData.userImageUrls,
                  );
                },
              ),
              const SizedBox(height: 16),
              // Second section with the graph cards
              const EmployeeGraph(),
              const SizedBox(height: 16),
              HoursWorkedCard(),
            ],
          ),
        ),
      ),
    );
  }
}
