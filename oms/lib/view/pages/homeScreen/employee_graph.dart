import 'package:flutter/material.dart';
import 'package:oms/model/ststusCardGraph.dart';
import 'package:oms/view/widgets/status_card_graph.dart';

class EmployeeGraph extends StatelessWidget {
  const EmployeeGraph({super.key});

  static final List<StatsCardGraphData> _statsCards = [
    StatsCardGraphData(
      // icon: Icons.person,
      image: 'assets/logos/user.png',
      title: 'Employees\nAttendance',
      subtitle: 'Increased vs last month',
      percentage: '▲ 12.8%',
      color: Colors.green,
      dataPoints: [], // graph removed
    ),
    StatsCardGraphData(
      // icon: Icons.person,
      image: 'assets/logos/late.png',
      title: 'Late\nEmployees',
      subtitle: 'Decreased vs last month',
      percentage: '▼ 12.8%',
      color: Colors.red,
      dataPoints: [],
    ),

    StatsCardGraphData(
      // icon: Icons.timer,
      image: 'assets/logos/overtime.png',
      title: 'Overtime\nEmployees',
      subtitle: 'Increased vs last month',
      percentage: '▲ 5.6%',
      color: Colors.green,
      dataPoints: [],
    ),
    StatsCardGraphData(
      // icon: Icons.article,
      image: 'assets/logos/leave.png',
      title: 'Leave\nEmployees',
      subtitle: 'Decreased vs last month',
      percentage: '▼ 8.5%',
      color: Colors.red,
      dataPoints: [],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Always show 2 cards per row (so 2 rows for 4 cards)
        int crossAxisCount = 2;
        // int crossAxisCount = constraints.maxWidth < 600 ? 1 : 2;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 12.0,
            crossAxisSpacing: 16.0,
            childAspectRatio: 1.2,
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
