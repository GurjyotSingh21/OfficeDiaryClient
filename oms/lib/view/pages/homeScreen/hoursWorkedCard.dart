// NEW: Hours Worked Card Widget
import 'package:flutter/material.dart';
import 'package:oms/model/hours_worked_data.dart';

class HoursWorkedCard extends StatefulWidget {
  const HoursWorkedCard({super.key});

  @override
  State<HoursWorkedCard> createState() => _HoursWorkedCardState();
}

class _HoursWorkedCardState extends State<HoursWorkedCard> {
  String _selectedOption = 'This Week';

  // Sample data for the list
  final List<HoursWorkedData> _hoursData = [
    HoursWorkedData(employeeName: "User 1", hoursWorked: 40),
    HoursWorkedData(employeeName: "User 2", hoursWorked: 20),
    HoursWorkedData(employeeName: "User 3", hoursWorked: 38),
    HoursWorkedData(employeeName: "User 4", hoursWorked: 37),
    HoursWorkedData(employeeName: "User 5", hoursWorked: 37),
    HoursWorkedData(employeeName: "User 6", hoursWorked: 35),
    HoursWorkedData(employeeName: "User 7", hoursWorked: 32),
    HoursWorkedData(employeeName: "User 8", hoursWorked: 31),
    HoursWorkedData(employeeName: "User 9", hoursWorked: 20),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: theme.dividerColor, width: 1),
      ),
      child: Column(
        children: [
          // Header with Title and Dropdown
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Hours Worked',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20.0),
                  border: Border.all(color: theme.dividerColor, width: 1),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedOption,
                    dropdownColor: theme.cardColor,
                    icon: Icon(
                      Icons.keyboard_arrow_down,
                      color: theme.iconTheme.color,
                    ),
                    items:
                        <String>[
                          'Today',
                          'Yesterday',
                          'This Week',
                          'This Month',
                          'Custom Date',
                        ].map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(
                              value,
                              style: theme.textTheme.bodyMedium,
                            ),
                          );
                        }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedOption = newValue!;
                        // TODO: fetch new data
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // List of employees and their hours
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _hoursData.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final data = _hoursData[index];
              return Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    backgroundImage: const NetworkImage(
                      "https://tse2.mm.bing.net/th/id/OIP.tHkKufBAhVbvD4o38lCb-wHaNK?cb=thfvnext&w=720&h=1280&rs=1&pid=ImgDetMain&o=7&rm=3",
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomProgressBar(
                      value: data.hoursWorked,
                      maxValue: data.totalHours,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${data.hoursWorked}h',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: theme.textTheme.bodyMedium?.color?.withValues(
                        alpha: 0.7,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          // Load More button
          TextButton(
            onPressed: () {
              // TODO: load more
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Load More', style: theme.textTheme.bodyMedium),
                const SizedBox(width: 4),
                Icon(Icons.add, size: 16, color: theme.iconTheme.color),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// NEW: Custom Progress Bar Widget
class CustomProgressBar extends StatelessWidget {
  final int value;
  final int maxValue;

  const CustomProgressBar({super.key, required this.value, this.maxValue = 40});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    double progress = value / maxValue;
    progress = progress.clamp(0, 1);

    return Container(
      height: 8,
      decoration: BoxDecoration(
        color: theme.dividerColor.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(4),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress,
        child: Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }
}
