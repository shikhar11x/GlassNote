import 'dart:async';

import 'package:flutter/foundation.dart';

class StudySession {
  const StudySession(this.endedAt, this.seconds, this.source);

  final DateTime endedAt;
  final int seconds;
  final String source;

  Map<String, dynamic> toJson() => {
    'endedAt': endedAt.toIso8601String(),
    'seconds': seconds,
    'source': source,
  };

  factory StudySession.fromJson(Map<String, dynamic> j) => StudySession(
    DateTime.parse(j['endedAt'] as String),
    j['seconds'] as int,
    j['source'] as String,
  );
}

class TimerController extends ChangeNotifier {
  TimerController(List<StudySession> initial) : sessions = [...initial];

  final List<StudySession> sessions;
  final laps = <Duration>[];
  void Function(List<StudySession>)? onSessionsChanged;
  VoidCallback? onCountdownDone;
  bool countdownMode = false;

  Timer? _ticker;
  Duration _banked = Duration.zero;
  DateTime? _startedAt;
  Duration countdownTotal = const Duration(minutes: 25);
  Duration _left = const Duration(minutes: 25);
  DateTime? _endsAt;

  // Times come from the clock, so slow ticks cannot make them drift.
  bool get stopwatchRunning => _startedAt != null;
  Duration get elapsed =>
      _banked +
      (_startedAt == null
          ? Duration.zero
          : DateTime.now().difference(_startedAt!));

  bool get countdownRunning => _endsAt != null;
  Duration get remaining {
    if (_endsAt == null) return _left;
    final d = _endsAt!.difference(DateTime.now());
    return d.isNegative ? Duration.zero : d;
  }

  Duration get today {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    return Duration(
      seconds: sessions
          .where((s) => !s.endedAt.isBefore(start))
          .fold(0, (sum, s) => sum + s.seconds),
    );
  }

  void setMode(bool countdown) {
    countdownMode = countdown;
    notifyListeners();
  }

  void toggleStopwatch() {
    if (stopwatchRunning) {
      _banked = elapsed;
      _startedAt = null;
    } else {
      _startedAt = DateTime.now();
    }
    _sync();
  }

  void lap() {
    laps.insert(0, elapsed);
    notifyListeners();
  }

  void resetStopwatch() {
    _banked = Duration.zero;
    _startedAt = null;
    laps.clear();
    _sync();
  }

  void saveStopwatch() {
    _record(elapsed, 'Stopwatch');
    resetStopwatch();
  }

  void setCountdown(Duration value) {
    countdownTotal = value;
    resetCountdown();
  }

  void toggleCountdown() {
    if (countdownRunning) {
      _left = remaining;
      _endsAt = null;
    } else {
      if (_left == Duration.zero) _left = countdownTotal;
      _endsAt = DateTime.now().add(_left);
    }
    _sync();
  }

  void resetCountdown() {
    _endsAt = null;
    _left = countdownTotal;
    _sync();
  }

  void removeSession(StudySession session) {
    sessions.remove(session);
    onSessionsChanged?.call(sessions);
    notifyListeners();
  }

  void addFocus(Duration d) {
    _record(d, 'Focus');
    notifyListeners();
  }

  void _record(Duration d, String source) {
    if (d.inSeconds < 1) return;
    sessions.insert(0, StudySession(DateTime.now(), d.inSeconds, source));
    onSessionsChanged?.call(sessions);
  }

  // The ticker only runs while something is being timed.
  void _sync() {
    if (stopwatchRunning || countdownRunning) {
      _ticker ??= Timer.periodic(
        const Duration(milliseconds: 100),
        (_) => _tick(),
      );
    } else {
      _ticker?.cancel();
      _ticker = null;
    }
    notifyListeners();
  }

  void _tick() {
    if (countdownRunning && remaining == Duration.zero) {
      _endsAt = null;
      _left = Duration.zero;
      _record(countdownTotal, 'Countdown');
      onCountdownDone?.call();
      _sync();
    } else {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
