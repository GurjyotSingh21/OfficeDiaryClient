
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
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: Colors.grey.shade300, width: 1),
      ),
      child: Column(
        children: [
          // Header with Title and Dropdown
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Hours Worked',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20.0),
                  border: Border.all(color: Colors.grey.shade300, width: 1),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedOption,
                    icon: const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
                    items: <String>['Today', 'Yesterday', 'This Week', 'This Month', 'Custom Date']
                        .map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value, style: TextStyle(color: Colors.grey.shade700)),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedOption = newValue!;
                        // Add logic here to fetch new data based on the selected option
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
                    backgroundColor: Colors.grey.shade200,
                    backgroundImage: NetworkImage("https://tse2.mm.bing.net/th/id/OIP.tHkKufBAhVbvD4o38lCb-wHaNK?cb=thfvnext&w=720&h=1280&rs=1&pid=ImgDetMain&o=7&rm=3"),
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
                    style: TextStyle(fontWeight: FontWeight.w500, color: Colors.grey.shade600),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          // Load More button
          TextButton(
            onPressed: () {
              // Add logic to load more data
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Load More', style: TextStyle(color: Colors.grey.shade700)),
                const SizedBox(width: 4),
                Icon(Icons.add, color: Colors.grey.shade700, size: 16),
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

  const CustomProgressBar({
    super.key,
    required this.value,
    this.maxValue = 40,
  });

  @override
  Widget build(BuildContext context) {
    double progress = value / maxValue;
    if (progress < 0) progress = 0;
    if (progress > 1) progress = 1;

    return Container(
      height: 8,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(4),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF6A5AE0), // Purple color from the image
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }
}

