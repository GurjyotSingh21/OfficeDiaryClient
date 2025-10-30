import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/services/attendance_service.dart';
import 'package:oms/view/widgets/toast.dart';
import 'package:toastification/toastification.dart';

class EmployeeClockOutScreen extends StatelessWidget {
  const EmployeeClockOutScreen({super.key});

  Future<void> _showConfirmClockOut(BuildContext context) async {
    final mediaQuery = MediaQuery.of(context);
    final maxHeight =
        mediaQuery.size.height -
        mediaQuery.padding.top -
        mediaQuery.padding.bottom -
        80; // leave 80 px padding

    await showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 36,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.10),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Confirm Clock-Out",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF23213A),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      "Once you clock out, you won't be able to edit this time.\nPlease double-check your hours before proceeding.",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF757299), fontSize: 16),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTimeDialogCard(
                            "Today",
                            "0hr",
                            const Color(0xFF7F60FB),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildTimeDialogCard(
                            "Overtime",
                            "10hr",
                            const Color(0xFF7F60FB),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          final attendanceService = AttendanceService();
                          try {
                            final result = await attendanceService.clockOut();
                            debugPrint("Result Message: $result");

                            if (context.mounted) {
                              showToast(
                                context,
                                "Success",
                                result["message"] ?? "Clocked Out",
                                ToastificationType.success,
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              showToast(
                                context,
                                "Error",
                                "Clock Out failed: $e",
                                ToastificationType.error,
                              );
                            }
                          }
                          Navigator.pop(context); // Close the bottom sheet
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7F60FB),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          "Yes, Clock out",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: Color(0xFF7F60FB),
                            width: 1.5,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          "No, Let me check",
                          style: TextStyle(
                            color: Color(0xFF7F60FB),
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTimeDialogCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F3FF),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            value,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Stack(
        children: [
          // Background content (Header and History List)
          Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      children: [
                        // This SizedBox creates space for the overlapping card above
                        const SizedBox(height: 200),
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
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          // --- Overlapping "Total Working Hour" Card ---
          Positioned(
            top: 160, // Adjust this value to control the vertical overlap
            left: 16,
            right: 16,
            child: _buildWorkingHourCard(context),
          ),
        ],
      ),
    );
  }

  // Header section
  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 220, // Provide a fixed height for the header area
      padding: EdgeInsets.only(top: 50, left: 16, right: 16),
      decoration: const BoxDecoration(color: Color(0xFF4838D1)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Column(
                children: [
                  SizedBox(height: 28),
                  IconButton(
                    tooltip: "Back",
                    onPressed: () {
                      context.pop();
                    },
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              const Text(
                "Let's Clock-Out!",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 0),
          const Padding(
            padding: EdgeInsets.only(left: 56.0),
            child: Text(
              "Don't miss your clock out schedule",
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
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
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 4),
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
              onPressed: () async {
                _showConfirmClockOut(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4838D1),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                "Clock Out",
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
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.grey, size: 16),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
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
        border: Border.all(color: Colors.grey.shade300, width: 1),
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            date,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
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
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
