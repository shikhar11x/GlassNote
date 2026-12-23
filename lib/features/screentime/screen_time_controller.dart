import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/services/foreground_app.dart';
import '../../core/services/idle_service.dart';
import '../habits/habits_controller.dart' show dayKey;

enum AppKind { productive, neutral, distracting }

class ScreenTimeController extends ChangeNotifier {
  ScreenTimeController(this.data) {
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _sample());
  }

  final Map<String, dynamic> data;
  VoidCallback? onSave;
  late final Timer _timer;
  DateTime _last = DateTime.now();
  int _unsaved = 0;

  static const _productive = [
    'code',
    'studio64',
    'devenv',
    'idea64',
    'pycharm64',
    'winword',
    'excel',
    'powerpnt',
    'windowsterminal',
    'acrobat',
    'glassnote',
  ];
  static const _distracting = [
    'steam',
    'discord',
    'vlc',
    'telegram',
    'whatsapp',
  ];

  Map<String, dynamic> _map(String key) =>
      data.putIfAbsent(key, () => <String, dynamic>{}) as Map<String, dynamic>;

  bool get paused => data['paused'] as bool? ?? false;

  Map<String, int> usage(DateTime day) =>
      Map<String, int>.from(_map('days')[dayKey(day)] as Map? ?? {});

  int total(DateTime day) => usage(day).values.fold(0, (sum, s) => sum + s);

  AppKind kind(String app) {
    final saved = _map('kinds')[app] as String?;
    if (saved != null) return AppKind.values.byName(saved);
    final name = app.toLowerCase();
    if (_productive.contains(name)) return AppKind.productive;
    if (_distracting.contains(name)) return AppKind.distracting;
    return AppKind.neutral;
  }

  void setKind(String app, AppKind value) {
    _map('kinds')[app] = value.name;
    _save();
  }

  void togglePause() {
    data['paused'] = !paused;
    _save();
  }

  void _save() {
    _unsaved = 0;
    onSave?.call();
    notifyListeners();
  }

  void _sample() {
    final now = DateTime.now();
    final seconds = (now.difference(_last).inMilliseconds / 1000).round();
    _last = now;
    // A long gap means the laptop was asleep.
    if (paused || seconds > 30 || IdleService.idleTime().inMinutes >= 5) {
      return;
    }
    final app = ForegroundApp.name();
    if (app == null || app == 'LockApp') return;

    final days = _map('days');
    final today = days.putIfAbsent(
      dayKey(now),
      () => <String, dynamic>{},
    ) as Map<String, dynamic>;
    today[app] = (today[app] as int? ?? 0) + seconds;

    // Keep 30 days of history.
    final oldest = dayKey(DateTime(now.year, now.month, now.day - 29));
    days.removeWhere((key, _) => key.compareTo(oldest) < 0);

    if (++_unsaved >= 6) {
      _save(); // every 30 seconds is enough for the disk
    } else {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }
}
