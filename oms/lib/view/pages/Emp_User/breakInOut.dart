import 'dart:async';
import 'dart:math' as math;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/services/break_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;


class BreakInOutScreen extends StatefulWidget {
  const BreakInOutScreen({super.key});

  @override
  State<BreakInOutScreen> createState() => _BreakInOutScreenState();
}

class _BreakInOutScreenState extends State<BreakInOutScreen> {
  // --- Configuration ---
  static const int _totalBreakSessionSeconds = 60 * 60; // 1 hour fallback
  static const int _totalBreakSessionMinutes = 60;

  // SharedPreferences keys
  static const String _kIsRunning = 'break_is_running';
  static const String _kBreakStartEpoch = 'break_start_epoch';
  static const String _kRemainingAtStart = 'break_remaining_at_start';
  static const String _kUsedAtStart = 'break_used_at_start';
  static const String _kLastKnownRemaining = 'break_last_known_remaining';
  static const String _kLastKnownUsed = 'break_last_known_used';

  // --- State Variables ---
  Timer? _timer;
  int _remainingSeconds = _totalBreakSessionSeconds;
  int _usedSeconds = 0;
  bool _isTimerRunning = false;
  int? _breakStartEpoch; // milliseconds since epoch, UTC
  int _remainingAtStart = _totalBreakSessionSeconds;
  int _usedAtStart = 0;

  final BreakService _breakService = BreakService();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    _restoreOrFetchState();
  }

  Future<void> _restoreOrFetchState() async {
    await _loadBreakState();

    // If timer is running, restore timer from persisted state
    if (_isTimerRunning && _breakStartEpoch != null) {
      _updateFromStart();
      if (_remainingSeconds > 0) {
        _startTimer();
      } else {
        await _clearRunningState();
        await _fetchRemainingBreakTiming();
      }
    } else {
      await _fetchRemainingBreakTiming();
    }
  }

  Future<void> _loadBreakState() async {
    final prefs = await SharedPreferences.getInstance();

    final lastKnownRemaining = prefs.getInt(_kLastKnownRemaining);
    final lastKnownUsed = prefs.getInt(_kLastKnownUsed);

    setState(() {
      _isTimerRunning = prefs.getBool(_kIsRunning) ?? false;
      _breakStartEpoch = prefs.getInt(_kBreakStartEpoch);
      _remainingAtStart =
          prefs.getInt(_kRemainingAtStart) ??
          lastKnownRemaining ??
          _totalBreakSessionSeconds;
      _usedAtStart = prefs.getInt(_kUsedAtStart) ?? lastKnownUsed ?? 0;
      _remainingSeconds = lastKnownRemaining ?? _remainingAtStart;
      _usedSeconds = lastKnownUsed ?? _usedAtStart;
    });
  }

  Future<void> _saveBreakState() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(_kIsRunning, _isTimerRunning);
    await prefs.setInt(_kLastKnownRemaining, _remainingSeconds);
    await prefs.setInt(_kLastKnownUsed, _usedSeconds);

    if (_isTimerRunning && _breakStartEpoch != null) {
      await prefs.setInt(_kBreakStartEpoch, _breakStartEpoch!);
      await prefs.setInt(_kRemainingAtStart, _remainingAtStart);
      await prefs.setInt(_kUsedAtStart, _usedAtStart);
    } else {
      await prefs.remove(_kBreakStartEpoch);
      await prefs.remove(_kRemainingAtStart);
      await prefs.remove(_kUsedAtStart);
    }
  }

  Future<void> _clearRunningState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kIsRunning, false);
    // Do NOT clear last known remaining/used!
    await prefs.remove(_kBreakStartEpoch);
    await prefs.remove(_kRemainingAtStart);
    await prefs.remove(_kUsedAtStart);

    setState(() {
      _isTimerRunning = false;
      _breakStartEpoch = null;
      // Keep _remainingSeconds and _usedSeconds as they are
      // so user can resume from here
    });
  }

  Future<void> _fetchRemainingBreakTiming() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      final response = await http.get(
        Uri.parse("${BreakService.baseUrl}/api/breaks/remaining"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        if (body["success"] == true) {
          final usedMinutesRaw = body["used"] ?? 0;
          final remainingMinutesRaw = body["remaining"] ?? 0;

          // backend gives minutes; clamp so total matches 60 minutes (UI policy)
          final int totalMinutes = _totalBreakSessionMinutes;
          final int usedMinutes = (usedMinutesRaw is num)
              ? usedMinutesRaw.toInt()
              : int.tryParse(usedMinutesRaw.toString()) ?? 0;
          final normalizedUsed = usedMinutes > totalMinutes
              ? totalMinutes
              : usedMinutes;
          final normalizedRemaining = totalMinutes - normalizedUsed;

          // Only update state if NOT running a live session!
          if (!_isTimerRunning) {
            setState(() {
              _usedSeconds = normalizedUsed * 60;
              _remainingSeconds = normalizedRemaining * 60;
              _usedAtStart = _usedSeconds;
              _remainingAtStart = _remainingSeconds;
            });
            await _saveBreakState();
          }
        }
      } else {
        debugPrint(
          "remaining API status: ${response.statusCode} body: ${response.body}",
        );
      }
    } catch (e) {
      debugPrint("Error fetching remaining break timing: $e");
    }
  }

  void _updateFromStart() {
    if (_breakStartEpoch == null) return;

    final nowEpoch = DateTime.now().toUtc().millisecondsSinceEpoch;
    final elapsedSec = ((nowEpoch - _breakStartEpoch!) / 1000).floor();
    int newRemaining = _remainingAtStart - elapsedSec;
    int newUsed = _usedAtStart + elapsedSec;

    if (newRemaining <= 0) {
      newRemaining = 0;
      newUsed = _usedAtStart + _remainingAtStart;
      final capUsed = _totalBreakSessionSeconds;
      if (newUsed > capUsed) newUsed = capUsed;
      _timer?.cancel();
      _breakStartEpoch = null;
      _isTimerRunning = false;
      _remainingAtStart = 0;
      _usedAtStart = newUsed;
    }
    setState(() {
      _remainingSeconds = newRemaining;
      _usedSeconds = newUsed;
    });
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateFromStart();
      _saveBreakState();

      if (!_isTimerRunning) {
        _clearRunningState();
      }
    });
  }

  Future<void> _toggleTimer() async {
    if (_isTimerRunning) {
      // STOP: Just pause the timer, do not reset values
      _updateFromStart(); // Get correct live snapshot
      try {
        await _breakService.breakEndEmployee();
      } catch (e) {
        debugPrint("breakEndEmployee error: $e");
      }
      _timer?.cancel();
      await _clearRunningState(); // Now only marks session as paused, not reset
      await _saveBreakState(); // Persist paused state values!
      setState(() {});
    } else {
      // START: Resume from where paused (use last-used/remaining)
      if (_remainingSeconds <= 0) {
        _remainingSeconds = _totalBreakSessionSeconds;
        _usedSeconds = 0;
      }
      _remainingAtStart = _remainingSeconds;
      _usedAtStart = _usedSeconds;
      _breakStartEpoch = DateTime.now().toUtc().millisecondsSinceEpoch;
      _isTimerRunning = true;
      _breakService.breakEmployee().catchError(
        (e) => debugPrint("breakEmployee error: $e"),
      );
      _startTimer();
      await _saveBreakState();
      setState(() {});
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _saveBreakState();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BreakInOut(
      remainingSeconds: _remainingSeconds,
      usedSeconds: _usedSeconds,
      totalBreakSessionSeconds: _totalBreakSessionSeconds,
      isTimerRunning: _isTimerRunning,
      onToggleTimer: () {
        _toggleTimer();
      },
    );
  }
}

// --- New UI Widget ---
class BreakInOut extends StatelessWidget {
  final int remainingSeconds;
  final int usedSeconds;
  final int totalBreakSessionSeconds;
  final bool isTimerRunning;
  final VoidCallback onToggleTimer;

  const BreakInOut({
    super.key,
    required this.remainingSeconds,
    required this.usedSeconds,
    required this.totalBreakSessionSeconds,
    required this.isTimerRunning,
    required this.onToggleTimer,
  });

  // --- Helper methods for formatting time ---
  String _formatTime(int seconds) {
    final minutes = (seconds / 60).floor();
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return "$minutes:${secs} min";
  }

  String _formatRemainingTime(int seconds) {
    if (seconds <= 0) return '0:00 min left';
    final minutes = (seconds / 60).floor();
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:${secs} min left';
  }

  @override
  Widget build(BuildContext context) {
    // --- UI Colors ---
    final primaryPurple = Theme.of(context).colorScheme.primary;
    const backgroundGrey = Color(0xFFF0F2F5);
    const cardGrey = Color(0xFFF8F9FA);

    final double progress = (remainingSeconds / totalBreakSessionSeconds).clamp(
      0.0,
      1.0,
    );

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
                padding: const EdgeInsets.fromLTRB(20, 60, 15, 80),
                color: primaryPurple,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // SizedBox(height: 20,),
                    IconButton(
                      onPressed: () {
                        context.pop();
                      },
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),

                    // 👇 Wrap column with Expanded
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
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
                            maxLines: 2, // allow wrapping into 2 lines
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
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
                  color: Theme.of(context).scaffoldBackgroundColor,
                  child: Column(
                    children: [
                      const SizedBox(height: 130),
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
                            isTimerRunning ? 'End Break' : 'Take a Break',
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
                              child: Text(
                                _formatTime(remainingSeconds),
                                style: TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(
                                    context,
                                  ).textTheme.bodyLarge?.color,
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
                    color: Colors.black.withAlpha(13), // 0.05*255
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                  BoxShadow(
                    color: Colors.black.withAlpha(7), // 0.03*255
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
                    'Break Session',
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
                          icon: Icons.hourglass_full,
                          label: 'Today',
                          value: _formatTime(usedSeconds),
                          color: primaryPurple,
                          cardColor: Theme.of(context).cardColor,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.timelapse,
                          label: 'Remaining',
                          value: _formatRemainingTime(remainingSeconds),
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
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: Theme.of(context).brightness == Brightness.light
            ? [
                BoxShadow(
                  color: Colors.black.withAlpha(13),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ]
            : null,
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
            overflow: TextOverflow.ellipsis,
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
