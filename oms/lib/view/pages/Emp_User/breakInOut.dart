import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

class BreakInOutScreen extends StatefulWidget {
  const BreakInOutScreen({super.key});

  @override
  State<BreakInOutScreen> createState() => _BreakInOutScreenState();
}

class _BreakInOutScreenState extends State<BreakInOutScreen> {
  // --- Configuration ---
  static const int _totalWorkSessionSeconds = 60 * 60; // 1 hour total

  // --- State Variables ---
  Timer? _timer;
  int _secondsWorked = 12 * 60; // Start at 12 minutes
  bool _isTimerRunning = true;

  @override
  void initState() {
    super.initState();
    // Start the timer as soon as the screen loads
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsWorked < _totalWorkSessionSeconds) {
        setState(() {
          _secondsWorked++;
        });
      } else {
        // Stop the timer if the full hour is worked
        setState(() {
          _isTimerRunning = false;
        });
        timer.cancel();
      }
    });
  }

  void _toggleTimer() {
    setState(() {
      if (_isTimerRunning) {
        _timer?.cancel();
      } else {
        _startTimer();
      }
      _isTimerRunning = !_isTimerRunning;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BreakInOut(
      secondsWorked: _secondsWorked,
      isTimerRunning: _isTimerRunning,
      onToggleTimer: _toggleTimer,
      totalWorkSessionSeconds: _totalWorkSessionSeconds,
    );
  }
}

// --- New UI Widget ---
class BreakInOut extends StatelessWidget {
  final int secondsWorked;
  final int totalWorkSessionSeconds;
  final bool isTimerRunning;
  final VoidCallback onToggleTimer;

  const BreakInOut({
    super.key,
    required this.secondsWorked,
    required this.totalWorkSessionSeconds,
    required this.isTimerRunning,
    required this.onToggleTimer,
  });

  // --- Helper methods for formatting time ---
  String _formatWorkedTime(int seconds) {
    return '${(seconds / 60).floor()}min';
  }

  String _formatRemainingTime(int seconds) {
    final remainingSeconds = totalWorkSessionSeconds - seconds;
    return '${(remainingSeconds / 60).floor()} mins left';
  }

  String _formatProgressMinutes(int seconds) {
    final minutes = (seconds / 60).floor().toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return "$minutes:$secs";
  }

  @override
  Widget build(BuildContext context) {
    // --- UI Colors ---
    final primaryPurple = Theme.of(context).colorScheme.primary;
    const lightPurple = Color(0xFFC8C8F0);
    const backgroundGrey = Color(0xFFF0F2F5);
    const cardGrey = Color(0xFFF8F9FA);
    const textDark = Color(0xFF333333);
    const textLight = Color(0xFF6C757D);

    final double progress = secondsWorked / totalWorkSessionSeconds;

    return Scaffold(
      backgroundColor: backgroundGrey,
      body: Stack(
        children: [
          // --- Background Layout ---
          Column(
            children: [
              // Purple Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(25, 60, 25, 80),
                color: primaryPurple,
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Time for a Break!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Relax and recharge — you\'ve got up to 1 hour.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              // White Body
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: BorderRadius.only(
                      // topLeft: Radius.circular(20),
                      // topRight: Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(
                        height: 130,
                      ), // leave space for floating card
                      // --- Action Button ---
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: onToggleTimer,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryPurple,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            isTimerRunning ? 'Take a Break' : 'Resume Work',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      // --- Progress Circle ---
                      Center(
                        child: SizedBox(
                          width: 250,
                          height: 250,
                          child: CustomPaint(
                            painter: _ProgressPainter(
                              progress: progress,
                              backgroundColor: cardGrey,
                              progressColor: Theme.of(
                                context,
                              ).colorScheme.primary,
                            ),
                            child: Center(
                              child: RichText(
                                textAlign: TextAlign.center,
                                text: TextSpan(
                                  text: _formatProgressMinutes(secondsWorked),
                                  style: TextStyle(
                                    fontSize: 48,
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(
                                      context,
                                    ).textTheme.bodyLarge?.color,
                                  ),
                                  children: <TextSpan>[
                                    TextSpan(
                                      text: ' min',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w500,
                                        color: Theme.of(
                                          context,
                                        ).textTheme.bodyMedium?.color,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // --- Floating Card ---
          Positioned(
            top: 180,
            left: 20,
            right: 20,
            child: Container(
              height: 190,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),

                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    spreadRadius: 3,
                    blurRadius: 5,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Working Hour',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.access_time_filled,
                          label: 'Today',
                          value: _formatWorkedTime(secondsWorked),
                          color: primaryPurple,
                          cardColor: Theme.of(context).cardColor,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.timelapse,
                          label: 'Time remaining',
                          value: _formatRemainingTime(secondsWorked),
                          color: primaryPurple,
                          cardColor: Theme.of(context).cardColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final Color cardColor;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.cardColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: Theme.of(context).brightness == Brightness.light
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ]
            : null,
        // border: Border.all(color: Theme.of(context).dividerColor)
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
        ],
      ),
    );
  }
}

// --- Custom Painter for the Circular Progress Bar ---
class _ProgressPainter extends CustomPainter {
  final double progress;
  final Color backgroundColor;
  final Color progressColor;

  _ProgressPainter({
    required this.progress,
    required this.backgroundColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = 18.0;

    // Paint for the background circle
    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    // Paint for the progress arc
    final progressPaint = Paint()
      ..color = progressColor
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Draw the background circle
    canvas.drawCircle(center, radius, backgroundPaint);

    // Draw the progress arc
    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2, // Start angle from the top
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
