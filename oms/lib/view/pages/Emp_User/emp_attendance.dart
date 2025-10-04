import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/view/widgets/threeBar_loading.dart';
import 'package:oms/controllers/services/attendance_service.dart';

class EmployeeAttendanceScreen extends StatefulWidget {
  const EmployeeAttendanceScreen({super.key});

  @override
  State<EmployeeAttendanceScreen> createState() =>
      _EmployeeAttendanceScreenState();
}

class _EmployeeAttendanceScreenState extends State<EmployeeAttendanceScreen> {
  List<Map<String, dynamic>> _attendanceRecords = [];
  bool _isLoading = true;
  String? _errorMessage;
  bool _isClockedIn = false;
  bool _isClockedOut = false;
  String timeToday = "";

  @override
  void initState() {
    super.initState();
    _fetchAttendanceStatus();
    _loadAttendanceSummary();
    _isLoading = true;
  }

  Future<void> _fetchAttendanceStatus() async {
    final attendanceService = AttendanceService();
    final status = await attendanceService.getTodayStatus();
    setState(() {
      _isClockedIn = status['clockedIn'];
      _isClockedOut = status['clockedOut'];
      _isLoading = false;
    });
  }

  Future<void> _loadAttendanceSummary() async {
    try {
      final attendanceService = AttendanceService();
      final records = await attendanceService.getAttendanceSummary();
      setState(() {
        _attendanceRecords = records;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  String get _attendanceButtonText {
    if (!_isClockedIn) return "Let's Clock In";
    if (_isClockedIn && !_isClockedOut) return "Let's Clock Out";
    return "You've Already Clocked Out";
  }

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
                            timeToday,
                            const Color(0xFF7F60FB),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildTimeDialogCard(
                            "Overtime",
                            "00H:00M",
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
                          if (!mounted) return;
                          setState(() => _isLoading = true);
                          final attendanceService = AttendanceService();
                          Navigator.pop(context); //close confirm dialog first

                          try {
                            await attendanceService.clockOut();
                            setState(() => _isClockedOut = true);

                            if (mounted) {
                              _showResultSheet(
                                context,
                                isSuccess: true,
                                title: "Clock-Out Successful!",
                                message:
                                    "Your clock-out was successful. See you tomorrow.",
                              );
                            }
                          } catch (e) {
                            if (!mounted) return;
                            if (e.toString().contains("Already")) {
                              _showResultSheet(
                                context,
                                isSuccess: false,
                                title: "Already Clocked Out",
                                message:
                                    "You have already clocked out for today. Your work has been recorded.",
                              );
                            } else {
                              _showResultSheet(
                                context,
                                isSuccess: false,
                                title: "Error",
                                message:
                                    "Something went wrong. Please try again later.",
                              );
                            }
                          } finally {
                            if (mounted) {
                              setState(() => _isLoading = false);
                            }
                          }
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
          Column(
            children: [
              _buildHeader(context),
              const SizedBox(height: 16),
              Expanded(
                child: _isLoading
                    ? Center(child: CircularProgressIndicator())
                    : _errorMessage != null
                    ? Center(child: Text(_errorMessage!))
                    : SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Column(
                            children: [
                              const SizedBox(height: 190),
                              ..._attendanceRecords.map((record) {
                                final date = record['date'];
                                final totalHours = record['totalHours'];
                                final checkin = record['checkin'];
                                final checkout = record['checkout'];

                                final timeRange = "$checkin - $checkout";

                                return Column(
                                  children: [
                                    _buildHistoryCard(
                                      context,
                                      date,
                                      totalHours,
                                      timeRange,
                                    ),
                                    const SizedBox(height: 12),
                                  ],
                                );
                              }),

                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          ),

          Positioned(
            top: 160,
            left: 16,
            right: 16,
            child: _buildWorkingHourCard(context),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 220,
      padding: const EdgeInsets.only(top: 50, left: 16, right: 16),
      decoration: const BoxDecoration(color: Color(0xFF4838D1)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Column(
                children: [
                  const SizedBox(height: 20),
                  IconButton(
                    tooltip: "Back",
                    onPressed: () => context.pop(),
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              Text(
                !_isClockedIn
                    ? "Let's Start Your Day!"
                    : _isClockedIn && !_isClockedOut
                    ? "Your are now active!"
                    : "Attendance saved!",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.only(left: 60.0),
            child: Text(
              !_isClockedIn
                  ? "Don't miss to mark your Attendance"
                  : _isClockedIn && !_isClockedOut
                  ? "Don't forget to Clock-out on time"
                  : "Your session has been saved",
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkingHourCard(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: AttendanceService().getEmployeeWorkedHours(),
      builder: (context, snapshot) {
        String todayTime = "00H:00M"; // default fallback
        String weekTime = "00H:00M";

        if (snapshot.connectionState == ConnectionState.waiting) {
          todayTime = "Loading...";
          weekTime = "Loading...";
        } else if (snapshot.hasError) {
          todayTime = "Loading Error";
          weekTime = "Loading Error";
        } else if (snapshot.hasData) {
          final data = snapshot.data!;
          if (data['running'] == true) {
            final hours = data['hours'].toString().padLeft(2, '0');
            final minutes = data['minutes'].toString().padLeft(2, '0');
            todayTime = "${hours}H:${minutes}M";
            weekTime = data['weekly'];
            timeToday = todayTime;
          } else if (data['running'] == false && _isClockedOut) {
            todayTime = data['lastSession'];
            weekTime = data['weekly'];
          } else {
            todayTime = "--H:--M";
            weekTime = data['weekly'];
          }
        }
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
                  _buildTimeInfo(context, Icons.today, "Today", todayTime),
                  _buildTimeInfo(
                    context,
                    Icons.calendar_today,
                    "This week Period",
                    weekTime,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading
                      ? null // 🔒 Disable button while loading
                      : !_isClockedIn
                      ? () async {
                          setState(() => _isLoading = true);
                          final attendanceService = AttendanceService();
                          try {
                            await attendanceService.clockIn();
                            _isClockedIn = true;
                            if (context.mounted) {
                              _showResultSheet(
                                context,
                                isSuccess: true,
                                title: "Clock-In Successful!",
                                message: "You have been Clocked-In.",
                              );
                            }
                          } catch (e) {
                            if (e.toString().contains("Already")) {
                              if (context.mounted) {
                                _showResultSheet(
                                  context,
                                  isSuccess: false,
                                  title: "Already Clocked In",
                                  message:
                                      "You have already clocked in for today.",
                                );
                              }
                            } else {
                              if (!context.mounted) return;
                              _showResultSheet(
                                context,
                                isSuccess: false,
                                title: "Error",
                                message:
                                    "Something went wrong. Please try again later.",
                              );
                            }
                          } finally {
                            if (mounted) {
                              setState(() => _isLoading = false);
                            }
                          }
                        }
                      : _isClockedIn && !_isClockedOut
                      ? () async {
                          if (context.mounted) {
                            _showConfirmClockOut(context);
                          }
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF4838D1),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                            ),
                            SizedBox(width: 12),
                            Text(
                              "Processing...",
                              style: TextStyle(
                                fontSize: 18,
                                color: Theme.of(context).colorScheme.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        )
                      : Text(
                          _attendanceButtonText,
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
      },
    );
  }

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
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              time,
              overflow: TextOverflow.ellipsis,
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

  void _showResultSheet(
    BuildContext context, {
    required bool isSuccess,
    required String title,
    required String message,
  }) {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) {
        Future.delayed(const Duration(seconds: 5), () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        });

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          height: 275,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSuccess ? Icons.check_circle_outline : Icons.error_outline,
                color: isSuccess ? Colors.green : Colors.red,
                size: 50,
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 40),
              const ThreeBarLoading(),
              const Spacer(),
            ],
          ),
        );
      },
    );
  }
}
