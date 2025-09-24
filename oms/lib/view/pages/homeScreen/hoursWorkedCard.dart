import 'package:flutter/material.dart';
import 'package:oms/controllers/services/attendance_service.dart';
import 'package:oms/model/hours_worked_data.dart';

class HoursWorkedCard extends StatefulWidget {
  const HoursWorkedCard({super.key});

  @override
  State<HoursWorkedCard> createState() => _HoursWorkedCardState();
}

class _HoursWorkedCardState extends State<HoursWorkedCard> {
  String _selectedOption = 'Today';
  bool _isLoading = false;
  String? _errorMessage;

  List<HoursWorkedData> _hoursData = [];

  final Map<String, String> _periodMap = {
    'Today': 'today',
    'This Week': 'week',
    'This Month': 'month',
  };

  @override
  void initState() {
    super.initState();
    _fetchData(); // load default
  }

  Future<void> _fetchData() async {
    final period = _periodMap[_selectedOption] ?? 'week';
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // ✅ Call the service method instead of writing API logic here
      final summary = await AttendanceService().getAdminWorkedHours(period);

      setState(() {
        _hoursData = summary
            .map(
              (item) => HoursWorkedData(
                employeeName: item['name'],
                hoursWorked:
                    double.tryParse(item['hours'].toString())?.toInt() ?? 0,
              ),
            )
            .toList();

        _hoursData.sort((a, b) => b.hoursWorked.compareTo(a.hoursWorked));
      });
    } catch (e) {
      setState(() {
        _errorMessage = "Error: $e";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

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
                    items: _periodMap.keys.map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value, style: theme.textTheme.bodyMedium),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() => _selectedOption = newValue);
                        _fetchData();
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Body
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (_errorMessage != null)
            Center(
              child: Text(
                _errorMessage!,
                style: theme.textTheme.bodyMedium?.copyWith(color: Colors.red),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _hoursData.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final data = _hoursData[index];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 👤 Employee name
                    Text(
                      data.employeeName,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Progress bar + hours in a row
                    Row(
                      children: [
                        // CircleAvatar(
                        //   radius: 20,
                        //   backgroundColor:
                        //       theme.colorScheme.surfaceContainerHighest,
                        //   backgroundImage: const NetworkImage(
                        //     "https://tse2.mm.bing.net/th/id/OIP.tHkKufBAhVbvD4o38lCb-wHaNK?cb=thfvnext&w=720&h=1280&rs=1&pid=ImgDetMain&o=7&rm=3",
                        //   ),
                        // ),
                        Expanded(
                          child: CustomProgressBar(
                            value: data.hoursWorked,
                            maxValue: _selectedOption == 'Today'
                                ? 8
                                : _selectedOption == 'This Week'
                                ? 48
                                : 170,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${data.hoursWorked}h',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                            color: theme.textTheme.bodyMedium?.color
                                ?.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// Custom Progress Bar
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
