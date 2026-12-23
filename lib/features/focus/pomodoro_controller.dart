import 'dart:async';

import 'package:flutter/foundation.dart';

import '../settings/models/app_settings.dart';
import '../timer/timer_controller.dart';

enum Phase { focus, shortBreak, longBreak }

class PomodoroController extends ChangeNotifier {
  PomodoroController(this.settings, this.history) {
    settings.addListener(notifyListeners);
  }

  final ValueNotifier<AppSettings> settings;
  final TimerController history;
  void Function(String title, String message)? onDone;

  Phase phase = Phase.focus;
  int rounds = 0;
  Timer? _ticker;
  DateTime? _endsAt;
  Duration? _left, _runTotal;

  bool get running => _endsAt != null;

  Duration get total =>
      _runTotal ??
      Duration(
        minutes: switch (phase) {
          Phase.focus => settings.value.focusMin,
          Phase.shortBreak => settings.value.shortMin,
          Phase.longBreak => settings.value.longMin,
        },
      );

  Duration get remaining {
    if (_endsAt == null) return _left ?? total;
    final d = _endsAt!.difference(DateTime.now());
    return d.isNegative ? Duration.zero : d;
  }

  void toggle() {
    if (running) {
      _left = remaining;
      _endsAt = null;
      _ticker?.cancel();
    } else {
      _runTotal ??= total;
      _endsAt = DateTime.now().add(_left ?? total);
      _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) {
        remaining == Duration.zero ? _finish() : notifyListeners();
      });
    }
    notifyListeners();
  }

  void select(Phase value) {
    phase = value;
    reset();
  }

  void reset() {
    _ticker?.cancel();
    _endsAt = null;
    _left = null;
    _runTotal = null;
    notifyListeners();
  }

  void _finish() {
    final wasFocus = phase == Phase.focus;
    if (wasFocus) {
      history.addFocus(total);
      rounds++;
    }
    select(
      !wasFocus
          ? Phase.focus
          : rounds % 4 == 0
          ? Phase.longBreak
          : Phase.shortBreak,
    );
    onDone?.call(
      wasFocus ? 'Focus complete' : 'Break over',
      wasFocus ? 'Time for a break.' : 'Ready for the next session?',
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    settings.removeListener(notifyListeners);
    super.dispose();
  }
}
