import 'dart:math';

import 'package:flutter/foundation.dart';

import '../timer/timer_controller.dart';

class GoalsController extends ChangeNotifier {
  GoalsController(this.days);
  final Map<String, dynamic> days;

  String _key(DateTime d) => d.toIso8601String().substring(0, 10);

  Map<String, dynamic> _day(DateTime d) => days.putIfAbsent(
    _key(d),
    () => <String, dynamic>{'goals': [], 'review': ''},
  );

  List goals(DateTime d) => days[_key(d)]?['goals'] as List? ?? [];
  String get review => days[_key(DateTime.now())]?['review'] as String? ?? '';

  void add(String text) {
    final list = _day(DateTime.now())['goals'] as List;
    if (text.trim().isEmpty || list.length >= 3) return;
    list.add({'t': text.trim(), 'd': false});
    notifyListeners();
  }

  void toggle(int i) {
    final goal = goals(DateTime.now())[i] as Map;
    goal['d'] = !(goal['d'] as bool);
    notifyListeners();
  }

  void remove(int i) {
    goals(DateTime.now()).removeAt(i);
    notifyListeners();
  }

  void setReview(String text) {
    _day(DateTime.now())['review'] = text;
    notifyListeners();
  }

  int done(DateTime d) => goals(d).where((g) => g['d'] == true).length;

  int focusMinutes(DateTime d, TimerController timer) =>
      timer.sessions
          .where((s) => s.source == 'Focus' && _key(s.endedAt) == _key(d))
          .fold(0, (sum, s) => sum + s.seconds) ~/
      60;

  /// 70 points for the three goals, 30 for the daily focus target.
  int score(DateTime d, TimerController timer, int target) =>
      (done(d) / 3 * 70 + min(focusMinutes(d, timer) / target, 1) * 30).round();
}
