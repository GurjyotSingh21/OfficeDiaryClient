import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/services/break_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BreakInOutScreen extends StatefulWidget {
  const BreakInOutScreen({super.key});

  @override
  State<BreakInOutScreen> createState() => _BreakInOutScreenState();
}

class _BreakInOutScreenState extends State<BreakInOutScreen> {
  static const int _totalBreakSessionSeconds = 60 * 60; // 1 hour
  static const int _totalBreakSessionMinutes = 60;

  // Keys
  static const String _kIsRunning = 'break_is_running';
  static const String _kBreakStartEpoch = 'break_start_epoch';
  static const String _kRemainingAtStart = 'break_remaining_at_start';
  static const String _kUsedAtStart = 'break_used_at_start';
  static const String _kLastKnownRemaining = 'break_last_known_remaining';
  static const String _kLastKnownUsed = 'break_last_known_used';

  Timer? _timer;
  int _remainingSeconds = _totalBreakSessionSeconds;
  int _usedSeconds = 0;
  bool _isTimerRunning = false;
  int? _breakStartEpoch;
  int _remainingAtStart = _totalBreakSessionSeconds;
  int _usedAtStart = 0;

  final BreakService _breakService = BreakService();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  late String _userKeyPrefix;
  bool _isCallingApi = false;

  @override
  void initState() {
    super.initState();
    _initializeAndRestoreState();
  }

  Future<void> _initializeAndRestoreState() async {
    final token = await _storage.read(key: 'jwt_token');
    _userKeyPrefix = _computeUserPrefix(token);

    await _loadBreakState();

    if (_isTimerRunning && _breakStartEpoch != null) {
      _updateFromStart();
      if (_remainingSeconds > 0) {
        _startTimer();
      } else {
        await _clearRunningState(keepLastKnown: true);
        await BreakService().breakEndEmployee();
      }
    } else {
      // Fetch backend only if local state is default
      if (_usedSeconds == 0 && _remainingSeconds == _totalBreakSessionSeconds) {
        await _fetchRemainingBreakTiming();
      }
    }
  }

  String _computeUserPrefix(String? token) {
    if (token == null || token.isEmpty) return 'anon';
    final clean = token.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
    return clean.length <= 12 ? clean : clean.substring(0, 12);
  }

  String _prefKey(String base) => '${_userKeyPrefix}_$base';

  Future<void> _loadBreakState() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      _isTimerRunning = prefs.getBool(_prefKey(_kIsRunning)) ?? false;
      _breakStartEpoch = prefs.getInt(_prefKey(_kBreakStartEpoch));
      _remainingAtStart =
          prefs.getInt(_prefKey(_kRemainingAtStart)) ??
          prefs.getInt(_prefKey(_kLastKnownRemaining)) ??
          _totalBreakSessionSeconds;
      _usedAtStart =
          prefs.getInt(_prefKey(_kUsedAtStart)) ??
          prefs.getInt(_prefKey(_kLastKnownUsed)) ??
          0;

      _remainingSeconds =
          prefs.getInt(_prefKey(_kLastKnownRemaining)) ?? _remainingAtStart;
      _usedSeconds = prefs.getInt(_prefKey(_kLastKnownUsed)) ?? _usedAtStart;
    });
  }

  Future<void> _saveBreakState() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(_prefKey(_kIsRunning), _isTimerRunning);
    await prefs.setInt(_prefKey(_kLastKnownRemaining), _remainingSeconds);
    await prefs.setInt(_prefKey(_kLastKnownUsed), _usedSeconds);

    if (_isTimerRunning && _breakStartEpoch != null) {
      await prefs.setInt(_prefKey(_kBreakStartEpoch), _breakStartEpoch!);
      await prefs.setInt(_prefKey(_kRemainingAtStart), _remainingAtStart);
      await prefs.setInt(_prefKey(_kUsedAtStart), _usedAtStart);
    } else {
      await prefs.remove(_prefKey(_kBreakStartEpoch));
      await prefs.remove(_prefKey(_kRemainingAtStart));
      await prefs.remove(_prefKey(_kUsedAtStart));
    }
  }

  Future<void> _clearRunningState({bool keepLastKnown = true}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefKey(_kIsRunning), false);

    await prefs.remove(_prefKey(_kBreakStartEpoch));
    await prefs.remove(_prefKey(_kRemainingAtStart));
    await prefs.remove(_prefKey(_kUsedAtStart));

    if (!keepLastKnown) {
      await prefs.remove(_prefKey(_kLastKnownRemaining));
      await prefs.remove(_prefKey(_kLastKnownUsed));
    }

    setState(() {
      _isTimerRunning = false;
      _breakStartEpoch = null;
    });
  }

  Future<void> _fetchRemainingBreakTiming() async {
    try {
      final body = await _breakService.getUserRemainingBreakTimingMap();

      final usedMinutesRaw = body['used'] ?? 0;
      final usedMinutes = (usedMinutesRaw is num)
          ? usedMinutesRaw.toInt()
          : int.tryParse(usedMinutesRaw.toString()) ?? 0;

      final normalizedUsed = usedMinutes > _totalBreakSessionMinutes
          ? _totalBreakSessionMinutes
          : usedMinutes;
      final normalizedRemaining = _totalBreakSessionMinutes - normalizedUsed;

      if (!_isTimerRunning &&
          _usedSeconds == 0 &&
          _remainingSeconds == _totalBreakSessionSeconds) {
        setState(() {
          _usedSeconds = normalizedUsed * 60;
          _remainingSeconds = normalizedRemaining * 60;
          _usedAtStart = _usedSeconds;
          _remainingAtStart = _remainingSeconds;
        });
        await _saveBreakState();
      }
    } catch (e) {
      debugPrint("Error fetching remaining break timing: $e");
    }
  }

  void _updateFromStart() {
    if (_breakStartEpoch == null) return;

    final nowEpoch = DateTime.now().toUtc().millisecondsSinceEpoch;
    final elapsedSec = ((nowEpoch - _breakStartEpoch!) / 1000).floor();
    if (elapsedSec < 0) return;

    int newRemaining = _remainingAtStart - elapsedSec;
    int newUsed = _usedAtStart + elapsedSec;

    if (newRemaining <= 0) {
      newRemaining = 0;
      final capUsed = _totalBreakSessionSeconds;
      newUsed = (_usedAtStart + _remainingAtStart).clamp(0, capUsed);

      _timer?.cancel();
      _breakStartEpoch = null;
      _isTimerRunning = false;
      _remainingAtStart = 0;
      _usedAtStart = newUsed;

      setState(() {
        _remainingSeconds = newRemaining;
        _usedSeconds = newUsed;
      });

      _saveBreakState();
      return;
    }

    setState(() {
      _remainingSeconds = newRemaining;
      _usedSeconds = newUsed;
    });
  }

  void _startTimer() {
    _timer?.cancel();
    _updateFromStart();
    _saveBreakState();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateFromStart();
      if (_remainingSeconds % 5 == 0 || _remainingSeconds <= 10) {
        _saveBreakState();
      }
      if (!_isTimerRunning) {
        _timer?.cancel();
        _clearRunningState(keepLastKnown: true);
      }
    });
  }

  Future<void> _toggleTimer() async {
    if (_isCallingApi) return;
    _isCallingApi = true;

    try {
      if (_isTimerRunning) {
        _updateFromStart();

        try {
          await _breakService.breakEndEmployee();
        } catch (e) {
          debugPrint("breakEndEmployee error: $e");
        }

        _timer?.cancel();
        await _clearRunningState(keepLastKnown: true);

        // Save snapshot immediately after ending break
        await _saveBreakState();
        setState(() {});
      } else {
        if (_remainingSeconds <= 0) {
          _remainingSeconds = _totalBreakSessionSeconds;
          _usedSeconds = 0;
        }

        _remainingAtStart = _remainingSeconds;
        _usedAtStart = _usedSeconds;
        _breakStartEpoch = DateTime.now().toUtc().millisecondsSinceEpoch;
        _isTimerRunning = true;

        try {
          await _breakService.breakEmployee();
        } catch (e) {
          debugPrint("breakEmployee error: $e");
        }

        _startTimer();
        await _saveBreakState();
        setState(() {});
      }
    } finally {
      _isCallingApi = false;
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

/// --- UI Widgets ---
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

  String _formatTime(int seconds) {
    final minutes = (seconds / 60).floor();
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return "$minutes:$secs min";
  }

  String _formatRemainingTime(int seconds) {
    if (seconds <= 0) return '0:00 min left';
    final minutes = (seconds / 60).floor();
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$secs min left';
  }

  @override
  Widget build(BuildContext context) {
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
          Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 60, 15, 80),
                color: primaryPurple,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      tooltip: "Back",
                      onPressed: () {
                        context.pop();
                      },
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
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
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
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
                    color: Colors.black.withAlpha(13),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                  BoxShadow(
                    color: Colors.black.withAlpha(7),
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
                    'Total Working Hours',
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
                          label: 'Time Remaining',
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

    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final progressPaint = Paint()
      ..color = progressColor
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    canvas.drawCircle(center, radius, backgroundPaint);

    final startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_ProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.progressColor != progressColor;
  }
}
