import 'package:flutter/material.dart';
import 'package:oms/model/ststusCardGraph.dart';
import 'package:oms/view/widgets/ststus_card_graph.dart';

class EmployeeGraph extends StatelessWidget {
  const EmployeeGraph({super.key});

  static final List<StatsCardGraphData> _statsCards = [
    StatsCardGraphData(
      icon: Icons.person_add_alt_1_outlined,
      title: 'Employees Attendance',
      subtitle: 'Increased vs last month',
      percentage: '12.8%',
      color: Colors.green,
      dataPoints: [1, 1.5, 1.4, 1.8, 1.6, 2.0, 1.9],
    ),
    StatsCardGraphData(
      icon: Icons.person_remove_outlined,
      title: 'Late Employees',
      subtitle: 'Decreased vs last month',
      percentage: '6.5%',
      color: Colors.red,
      dataPoints: [2, 1.8, 1.9, 1.5, 1.7, 1.4, 1.2],
    ),
    StatsCardGraphData(
      icon: Icons.article_outlined,
      title: 'Employees on Leave',
      subtitle: 'Increased vs last month',
      percentage: '5.9%',
      color: Colors.red,
      dataPoints: [2, 1.8, 1.9, 1.5, 1.7, 1.4, 1.2],
    ),
    StatsCardGraphData(
      icon: Icons.access_time,
      title: 'Overtime Employees',
      subtitle: 'Increased vs last month',
      percentage: '12.8%',
      color: Colors.green,
      dataPoints: [1, 1.5, 1.4, 1.8, 1.6, 2.0, 1.9],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsive breakpoint
        int crossAxisCount = constraints.maxWidth < 600 ? 1 : 2;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 11.0,
            crossAxisSpacing: 16.0,
            childAspectRatio: 2.8,
          ),
          itemCount: _statsCards.length,
          itemBuilder: (context, index) {
            final cardData = _statsCards[index];
            return StatsCardGraph(
              icon: cardData.icon,
              title: cardData.title,
              subtitle: cardData.subtitle,
              percentage: cardData.percentage,
              color: cardData.color,
              dataPoints: cardData.dataPoints,
            );
          },
        );
      },
    );
  }
}
