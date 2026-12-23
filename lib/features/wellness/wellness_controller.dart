import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/services/idle_service.dart';

const wellnessReminders = [
  (
    key: 'eye',
    title: 'Eye rest',
    message: 'Look about 6 metres away for 20 seconds.',
    presets: [20, 30],
  ),
  (
    key: 'stretch',
    title: 'Stretch',
    message: 'Stretch your neck, shoulders and back.',
    presets: [30, 45, 60],
  ),
  (
    key: 'water',
    title: 'Water',
    message: 'Drink some water.',
    presets: [30, 60, 90],
  ),
  (
    key: 'sit',
    title: 'Long sitting',
    message: 'Stand up and take a short walk.',
    presets: [60, 90, 120],
  ),
];

class WellnessController extends ChangeNotifier {
  WellnessController(this.intervals) {
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _tick());
  }

  final Map<String, dynamic> intervals; // minutes, 0 or missing = off
  VoidCallback? onChanged;
  void Function(String message)? onReminder;

  late final Timer _timer;
  final _active = <String, Duration>{};
  DateTime _last = DateTime.now();
  DateTime? pausedUntil;
  Duration sitting = Duration.zero;

  int interval(String key) => intervals[key] as int? ?? 0;

  bool get paused => pausedUntil?.isAfter(DateTime.now()) ?? false;

  void setInterval(String key, int minutes) {
    intervals[key] = minutes;
    _active.remove(key);
    onChanged?.call();
    notifyListeners();
  }

  void togglePause() {
    pausedUntil = paused ? null : DateTime.now().add(const Duration(hours: 1));
    notifyListeners();
  }

  void _tick() {
    final now = DateTime.now();
    final gap = now.difference(_last);
    _last = now;

    // A long gap means the laptop was asleep.
    if (gap.inMinutes >= 2 || IdleService.idleTime().inMinutes >= 5) {
      sitting = Duration.zero;
      for (final key in ['eye', 'stretch', 'sit']) {
        _active.remove(key); // water keeps counting from where it was
      }
      notifyListeners();
      return;
    }

    sitting += gap;
    final due = <String>[];
    if (!paused) {
      for (final r in wellnessReminders) {
        final minutes = interval(r.key);
        if (minutes == 0) continue;
        final total = (_active[r.key] ?? Duration.zero) + gap;
        _active[r.key] = total;
        if (total >= Duration(minutes: minutes)) {
          _active.remove(r.key);
          due.add('${r.title}: ${r.message}');
        }
      }
    }
    notifyListeners();
    if (due.isNotEmpty) onReminder?.call(due.join('\n\n'));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }
}
