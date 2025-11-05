import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/view/widgets/skeleton/emp_overtime_skeleton.dart';
import 'package:oms/view/widgets/threeBar_loading.dart';
import 'package:oms/blocs/overtime_details/overtime_details_bloc.dart';

class EmployeeOvertimeScreen extends StatefulWidget {
  const EmployeeOvertimeScreen({super.key});

  @override
  State<EmployeeOvertimeScreen> createState() => _EmployeeOvertimeScreenState();
}

class _EmployeeOvertimeScreenState extends State<EmployeeOvertimeScreen> {
  @override
  void initState() {
    super.initState();
    context.read<OvertimeDetailBloc>().add(LoadOvertimeStatus());
  }

  Future<void> _showConfirmClockOut(
    BuildContext parentContext,
    String timeToday,
    String weekTime,
  ) async {
    final mediaQuery = MediaQuery.of(parentContext);
    final maxHeight =
        mediaQuery.size.height -
        mediaQuery.padding.top -
        mediaQuery.padding.bottom -
        80;

    final overtimeBloc = parentContext.read<OvertimeDetailBloc>();

    await showModalBottomSheet(
      context: parentContext,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (modalContext) {
        return BlocProvider.value(
          value: overtimeBloc,
          child: Builder(
            builder: (innerContext) {
              final colorScheme = Theme.of(innerContext).colorScheme;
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
                        color: Theme.of(innerContext).cardColor,
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "Confirm Overtime-Out",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            "Once you end overtime, you won't be able to edit this time. "
                            "Please double-check your hours before proceeding.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: colorScheme.onSurface,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: _buildTimeDialogCard(
                                  innerContext,
                                  "Today",
                                  timeToday,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildTimeDialogCard(
                                  innerContext,
                                  "This Week",
                                  weekTime,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 30),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                debugPrint("CheckOut button tapped");
                                try {
                                  parentContext.read<OvertimeDetailBloc>().add(
                                    OvertimeOutRequested(),
                                  );
                                  debugPrint(
                                    "Success dispatching CheckOutRequested",
                                  );
                                } catch (e) {
                                  debugPrint(
                                    "Error dispatching CheckOutRequested: $e",
                                  );
                                }
                                Navigator.pop(innerContext);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(
                                  context,
                                ).colorScheme.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                              ),
                              child: const Text(
                                "Yes, Check out",
                                style: TextStyle(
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
                              onPressed: () => Navigator.pop(innerContext),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Theme.of(
                                  context,
                                ).colorScheme.onSurface,
                                side: BorderSide(
                                  color: Theme.of(context).colorScheme.primary,
                                  width: 1.8,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                "No, Let me check",
                                style: TextStyle(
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
          ),
        );
      },
    );
  }

  Widget _buildTimeDialogCard(
    BuildContext context,
    String title,
    String value,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final backgroundColor = colorScheme.surfaceContainerHighest.withValues(
      alpha: 0.4,
    );
    final primaryColor = colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: primaryColor, width: 2),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              color: primaryColor,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            value,
            style: TextStyle(
              color: colorScheme.onSurface,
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
                child: BlocConsumer<OvertimeDetailBloc, OvertimeDetailState>(
                  listener: (context, state) {
                    if (state is OvertimeOutSuccess) {
                      _showResultSheet(
                        context,
                        isSuccess: true,
                        title: "Overtime-Out Successful!",
                        message:
                            "Your overtime-out was successful. See you tomorrow.",
                      );
                      context.read<OvertimeDetailBloc>().add(
                        LoadOvertimeStatus(),
                      );
                    } else if (state is OvertimeOutFailure) {
                      _showResultSheet(
                        context,
                        isSuccess: false,
                        title: "Error",
                        message: state.message.contains("Already")
                            ? "You have already checked out for today. Your work has been recorded."
                            : "Something went wrong. Please try again later.",
                      );
                    } else if (state is OvertimeInSuccess) {
                      _showResultSheet(
                        context,
                        isSuccess: true,
                        title: "Overtime-In Successful!",
                        message: "You have been Checked-In.",
                      );
                      context.read<OvertimeDetailBloc>().add(
                        LoadOvertimeStatus(),
                      );
                    } else if (state is OvertimeInFailure) {
                      _showResultSheet(
                        context,
                        isSuccess: false,
                        title: "Error",
                        message:
                            "Something went wrong. Please try again later.",
                      );
                    }
                  },
                  builder: (context, state) {
                    if (state is OvertimeDetailLoading) {
                      return const EmpOvertimeSkeleton();
                    } else if (state is OvertimeDetailError) {
                      return Center(child: Text(state.message));
                    } else if (state is OvertimeDetailLoaded) {
                      return SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Column(
                            children: [
                              const SizedBox(height: 190),
                              ...state.records.map((record) {
                                final date = record['date'] ?? '--';
                                final totalHours =
                                    record['total_duration'] ?? '--';
                                final checkin = record['start_time'] ?? '--';
                                final checkout = record['end_time'] ?? '--';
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
                      );
                    }
                    return const EmpOvertimeSkeleton();
                  },
                ),
              ),
            ],
          ),
          Positioned(
            top: 160,
            left: 16,
            right: 16,
            child: BlocBuilder<OvertimeDetailBloc, OvertimeDetailState>(
              builder: (context, state) {
                String todayTime = "00H:00M";
                String weekTime = "00H:00M";
                bool isLoading = false;
                bool isOvertimeIn = false;
                bool isOvertimeOut = false;

                if (state is OvertimeDetailLoading) {
                  isLoading = true;
                } else if (state is OvertimeDetailLoaded) {
                  final workedHours = state.workedHours;
                  if (workedHours['running'] == true) {
                    final hours = workedHours['hours'].toString().padLeft(
                      2,
                      '0',
                    );
                    final minutes = workedHours['minutes'].toString().padLeft(
                      2,
                      '0',
                    );
                    todayTime = "${hours}H:${minutes}M";
                    weekTime = workedHours['weekly'];
                  } else if (workedHours['running'] == false &&
                      state.isOvertimeOut) {
                    todayTime = workedHours['lastSession'];
                    weekTime = workedHours['weekly'];
                  } else {
                    todayTime = "--H:--M";
                    weekTime = workedHours['weekly'];
                  }
                  isOvertimeIn = state.isOvertimeIn;
                  isOvertimeOut = state.isOvertimeOut;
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
                        "Total Overtime Hours",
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
                          _buildTimeInfo(
                            context,
                            Icons.today,
                            "Today",
                            todayTime,
                          ),
                          const SizedBox(width: 16),
                          _buildTimeInfo(
                            context,
                            Icons.calendar_today,
                            "This Week",
                            weekTime,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: isLoading
                              ? null
                              : !isOvertimeIn
                              ? () {
                                  context.read<OvertimeDetailBloc>().add(
                                    OvertimeInRequested(),
                                  );
                                }
                              : isOvertimeIn && !isOvertimeOut
                              ? () {
                                  _showConfirmClockOut(
                                    context,
                                    todayTime,
                                    weekTime,
                                  );
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.primary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: isLoading
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Theme.of(
                                                context,
                                              ).colorScheme.onSurface,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      "Processing...",
                                      style: TextStyle(
                                        fontSize: 18,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurface,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                )
                              : Text(
                                  !isOvertimeIn
                                      ? "Let's Check In"
                                      : isOvertimeIn && !isOvertimeOut
                                      ? "Let's Check Out"
                                      : "You've Already Checked Out",
                                  style: const TextStyle(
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return BlocBuilder<OvertimeDetailBloc, OvertimeDetailState>(
      builder: (context, state) {
        bool isOvertimeIn = false;
        bool isOvertimeOut = false;

        if (state is OvertimeDetailLoaded) {
          isOvertimeIn = state.isOvertimeIn;
          isOvertimeOut = state.isOvertimeOut;
        }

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
                    !isOvertimeIn
                        ? "You are a Hustler!"
                        : isOvertimeIn && !isOvertimeOut
                        ? "Overtime has started!"
                        : "Overtime is recorded!",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(left: 60.0),
                child: Text(
                  !isOvertimeIn
                      ? "Don't forget to mark overtime"
                      : isOvertimeIn && !isOvertimeOut
                      ? "Don't forget to Check-Out "
                      : "Thank you for your Hardwork",
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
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
              _buildHistoryDetail(context, "Overtime In & Out", clockInOut),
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
        Future.delayed(const Duration(seconds: 2), () {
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