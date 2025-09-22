import 'package:flutter/material.dart';
import 'package:oms/view/widgets/threeBar_loading.dart';
import 'package:oms/controllers/services/attendance_service.dart';

class EmployeeClockInScreen extends StatefulWidget {
  const EmployeeClockInScreen({super.key});

  @override
  State<EmployeeClockInScreen> createState() => _EmployeeClockInScreenState();
}

class _EmployeeClockInScreenState extends State<EmployeeClockInScreen> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(context),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildWorkingHourCard(context),
                  const SizedBox(height: 20),
                  _buildHistoryCard(
                    context,
                    "27 September 2024",
                    "08:00:00 hrs",
                    "09:00 AM - 05:00 PM",
                  ),
                  const SizedBox(height: 12),
                  _buildHistoryCard(
                    context,
                    "26 September 2024",
                    "08:00:00 hrs",
                    "09:00 AM - 05:00 PM",
                  ),
                  const SizedBox(height: 12),
                  _buildHistoryCard(
                    context,
                    "25 September 2024",
                    "08:00:00 hrs",
                    "09:00 AM - 05:00 PM",
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Header section
  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 20,
        bottom: 20,
        left: 20,
        right: 20,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF4838D1),
        borderRadius: BorderRadius.only(
          // bottomLeft: Radius.circular(30),
          // bottomRight: Radius.circular(30),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(
                      Icons.arrow_circle_left_outlined,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const Text(
                    "Let's Clock-In!",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                "Don't miss your clock in schedule",
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // "Total Working Hour" card
  Widget _buildWorkingHourCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 5,
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Total Working Hour",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildTimeInfo(context, Icons.today, "Today", "00:00 Hrs"),
              _buildTimeInfo(
                context,
                Icons.calendar_today,
                "This week Period",
                "32:00 Hrs",
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading
                  ? null
                  : () async {
                      setState(() {
                        _isLoading = true;
                      });

                      final attendanceService = AttendanceService();
                      try {
                        await attendanceService.clockIn();

                        if (context.mounted) {
                          showModalBottomSheet(
                            context: context,
                            isDismissible:
                                false, // prevent closing by tapping outside
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(30),
                              ),
                            ),
                            builder: (context) {
                              Future.delayed(const Duration(seconds: 3), () {
                                Navigator.of(
                                  context,
                                ).pop(); // Close the bottom sheet
                              });
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 20,
                                ),
                                height: 200,
                                child: Stack(
                                  children: [
                                    Center(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            "Clock-In Successful!",
                                            style: TextStyle(
                                              fontSize: 22,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            "You're all set! Your clock-in was successful. Heading over to your dashboard to see your assigned tasks.",
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 16,
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Positioned(
                                      bottom: 1,
                                      left: 0,
                                      right: 0,
                                      child: Center(child: ThreeBarLoading()),
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          // ScaffoldMessenger.of(context).showSnackBar(
                          //   SnackBar(content: Text("Clock In failed: $e")),
                          // );
                          showModalBottomSheet(
                            context: context,
                            isDismissible:
                                false, // prevent closing by tapping outside
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(30),
                              ),
                            ),
                            builder: (context) {
                              Future.delayed(const Duration(seconds: 2), () {
                                Navigator.of(
                                  context,
                                ).pop(); // Close the bottom sheet
                              });

                              return Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 20,
                                ),
                                height: 200,
                                child: Stack(
                                  children: [
                                    Center(
                                      child: Column(
                                        children: [
                                          Text(
                                            "Already Clocked In",
                                            style: TextStyle(
                                              fontSize: 22,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            "You have already clocked in for today. Please check your dashboard for details.",
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 16,
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Positioned(
                                      bottom: 1,
                                      left: 0,
                                      right: 0,
                                      child: Center(child: ThreeBarLoading()),
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        }
                      } finally {
                        if (mounted) {
                          setState(() {
                            _isLoading = false;
                          });
                        }
                      }
                    },

              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4838D1),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isLoading
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          "Processing...",
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    )
                  : const Text(
                      "Clock In",
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper for time info in the working hour card
  Widget _buildTimeInfo(
    BuildContext context,
    IconData icon,
    String label,
    String time,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.grey, size: 16),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            time,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  // Clock-in history card
  Widget _buildHistoryCard(
    BuildContext context,
    String date,
    String totalHours,
    String clockInOut,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey, width: 0.2),
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.05),
            spreadRadius: 2,
            blurRadius: 5,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            date,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildHistoryDetail(context, "Total Hours", totalHours),
              _buildHistoryDetail(context, "Clock in & Out", clockInOut),
            ],
          ),
        ],
      ),
    );
  }

  // Helper for details in the history card
  Widget _buildHistoryDetail(BuildContext context, String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
