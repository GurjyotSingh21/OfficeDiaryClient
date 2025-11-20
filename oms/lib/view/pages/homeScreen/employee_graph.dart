import 'package:flutter/material.dart';
import '/model/statusCardGraph.dart';
import '/view/widgets/status_card_graph.dart';

class EmployeeGraph extends StatelessWidget {
  const EmployeeGraph({super.key});

  static final List<StatusCardGraphData> _statsCards = [
    StatusCardGraphData(
      // icon: Icons.person,
      image: 'assets/logos/user.png',
      title: 'Employees\nAttendance',
      subtitle: 'Increased vs last month',
      percentage: '▲ 12.8%',
      color: Colors.green,
    ),
    StatusCardGraphData(
      // icon: Icons.person,
      image: 'assets/logos/late.png',
      title: 'Late\nEmployees',
      subtitle: 'Decreased vs last month',
      percentage: '▼ 12.8%',
      color: Colors.red,
    ),

    StatusCardGraphData(
      // icon: Icons.timer,
      image: 'assets/logos/overtime.png',
      title: 'Overtime\nEmployees',
      subtitle: 'Increased vs last month',
      percentage: '▲ 5.6%',
      color: Colors.green,
    ),
    StatusCardGraphData(
      // icon: Icons.article,
      image: 'assets/logos/leave.png',
      title: 'Leave\nEmployees',
      subtitle: 'Decreased vs last month',
      percentage: '▼ 8.5%',
      color: Colors.red,
    ),
  ];

  int _getCrossAxisCount(double width) {
    if (width >= 1200) return 4; // large desktop
    if (width >= 900) return 4; // small desktop
    if (width >= 600) return 2; // tablet
    return 2; // mobile
  }

  double _getAspectRatio(double width) {
    if (width >= 1200) return 1.6;
    if (width >= 900) return 1.4;
    return 1.2;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double width = constraints.maxWidth;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: _getCrossAxisCount(width),
            mainAxisSpacing: 16.0,
            crossAxisSpacing: 16.0,
            childAspectRatio: _getAspectRatio(width),
          ),
          itemCount: _statsCards.length,
          itemBuilder: (context, index) {
            final cardData = _statsCards[index];
            return StatsCardGraph(
              // icon: cardData.icon,
              image: cardData.image,
              title: cardData.title,
              subtitle: cardData.subtitle,
              percentage: cardData.percentage,
              color: cardData.color,
            );
          },
        );
      },
    );
  }
}
