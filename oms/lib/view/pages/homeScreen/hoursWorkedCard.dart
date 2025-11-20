import 'dart:math' as math;
import 'package:flutter/material.dart';
import '/controllers/services/attendance_service.dart';
import '/model/hours_worked_data.dart';

class HoursWorkedCard extends StatefulWidget {
  const HoursWorkedCard({super.key});

  @override
  State<HoursWorkedCard> createState() => _HoursWorkedCardState();
}

String formatDecimalHours(double hours) {
  final totalMinutes = (hours * 60).round();
  final hh = (totalMinutes ~/ 60).toString().padLeft(2, '0');
  final mm = (totalMinutes % 60).toString().padLeft(2, '0');
  return "$hh:${mm}h";
}

class _HoursWorkedCardState extends State<HoursWorkedCard> {
  String _selectedOption = 'Today';
  bool _isLoading = false;
  String? _errorMessage;

  List<HoursWorkedData> _hoursData = [];
  int _visibleItemCount = 5; // Controls how many items are visible

  final Map<String, String> _periodMap = {
    'Today': 'today',
    'Yesterday': 'yesterday',
    'This Week': 'week',
    'This Month': 'month',
  };

  bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= 900;

  bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= 600 &&
      MediaQuery.of(context).size.width < 900;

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
      _visibleItemCount = 5; // **FIX**: Reset to 5 on every new data fetch
    });

    try {
      final summary = await AttendanceService().getAdminWorkedHours(period);

      setState(() {
        _hoursData = summary
            .map(
              (item) => HoursWorkedData(
                employeeName: item['name'],
                hoursWorked:
                    double.tryParse(item['worked_hours'].toString()) ?? 0,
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

  void _showMore() {
    setState(() {
      // **FIX**: Increase visible count, but not beyond the total list length
      _visibleItemCount = math.min(_visibleItemCount + 5, _hoursData.length);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900), // desktop width cap
        child: Container(
          padding: EdgeInsets.all(isDesktop(context) ? 24 : 16),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(12.0),
            border: Border.all(color: theme.dividerColor),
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
                      fontSize: isDesktop(context) ? 22 : 18,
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
                            child: Text(
                              value,
                              style: theme.textTheme.bodyMedium,
                            ),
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
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.red,
                    ),
                  ),
                )
              else if (_hoursData.isEmpty)
                Center(
                  child: Text(
                    'No data available.',
                    style: theme.textTheme.bodyMedium,
                  ),
                )
              else
                // **FIX**: Wrap ListView and Button in a Column
                Column(
                  children: [
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      // **FIX**: Limit the item count to the visible number
                      itemCount: math.min(_hoursData.length, _visibleItemCount),
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 16),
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
                                fontSize: isDesktop(context) ? 18 : 14,
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Progress bar + hours in a row
                            Row(
                              children: [
                                Expanded(
                                  flex: isDesktop(context) ? 3 : 2,
                                  child: CustomProgressBar(
                                    value: data.hoursWorked,
                                    maxValue:
                                        _selectedOption == 'Today' ||
                                            _selectedOption == 'Yesterday'
                                        ? 8
                                        : _selectedOption == 'This Week'
                                        ? 48
                                        : 170,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  formatDecimalHours(data.hoursWorked),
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

                    // **FIX**: Conditionally show the "Show More" button
                    if (_visibleItemCount < _hoursData.length)
                      Padding(
                        padding: EdgeInsets.only(
                          top: isDesktop(context) ? 24 : 16,
                        ),
                        child: Center(
                          child: OutlinedButton(
                            onPressed: _showMore,
                            child: Text(
                              'Show More',
                              style: TextStyle(
                                fontSize: isDesktop(context) ? 18 : 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// Custom Progress Bar (No changes needed here)
class CustomProgressBar extends StatelessWidget {
  final double value;
  final int maxValue;

  const CustomProgressBar({super.key, required this.value, this.maxValue = 40});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    double progress = (value > 0 && maxValue > 0) ? (value / maxValue) : 0;
    progress = progress.clamp(0, 1);

    return Container(
      height: 8,
      decoration: BoxDecoration(
        color: theme.dividerColor.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(4),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: progress,
          backgroundColor: Colors.transparent,
          valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
        ),
      ),
    );
  }
}
