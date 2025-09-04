import 'package:flutter/material.dart';
import 'package:oms/model/ststusCardGraph.dart';
import 'package:oms/view/widgets/ststus_card_graph.dart';

class EmployeeGraph extends StatelessWidget {
  const EmployeeGraph({super.key});

  static final List<StatsCardGraphData> _statsCards = [
    StatsCardGraphData(
      icon: Icons.person_add_alt_1_outlined,
      title: 'Employees \n Attendance',
      subtitle: 'Increased vs last month',
      percentage: '12.8%',
      color: Colors.green,
      dataPoints: [], // graph removed
    ),
    StatsCardGraphData(
      icon: Icons.person_remove_outlined,
      title: 'Late Employees',
      subtitle: 'Decreased vs last month',
      percentage: '6.5%',
      color: Colors.red,
      dataPoints: [],
    ),
    StatsCardGraphData(
      icon: Icons.article_outlined,
      title: 'Employees on Leave',
      subtitle: 'Increased vs last month',
      percentage: '5.9%',
      color: Colors.red,
      dataPoints: [],
    ),
    StatsCardGraphData(
      icon: Icons.access_time,
      title: 'Overtime Employees',
      subtitle: 'Increased vs last month',
      percentage: '12.8%',
      color: Colors.green,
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
              icon: cardData.icon,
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
