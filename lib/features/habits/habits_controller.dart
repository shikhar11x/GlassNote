import 'dart:async';

import 'package:flutter/foundation.dart';

String dayKey(DateTime d) => d.toIso8601String().substring(0, 10);

class Habit {
  Habit(
    this.id,
    this.name,
    this.target, {
    this.step = 1,
    this.everyHours = 0,
    DateTime? created,
    Map<String, int>? log,
  }) : created = created ?? DateTime.now(),
       log = log ?? {};

  final String id, name;
  final int target, step, everyHours;
  final DateTime created;
  final Map<String, int> log; // date -> amount done

  int amount(DateTime d) => log[dayKey(d)] ?? 0;
  bool doneOn(DateTime d) => amount(d) >= target;

  /// Days in a row. An unfinished today does not break the streak yet.
  int get streak {
    var d = DateTime.now();
    if (!doneOn(d)) d = DateTime(d.year, d.month, d.day - 1);
    var count = 0;
    while (doneOn(d)) {
      count++;
      d = DateTime(d.year, d.month, d.day - 1);
    }
    return count;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'target': target,
    'step': step,
    'everyHours': everyHours,
    'created': created.toIso8601String(),
    'log': log,
  };

  factory Habit.fromJson(Map<String, dynamic> j) => Habit(
    j['id'] as String,
    j['name'] as String,
    j['target'] as int,
    step: j['step'] as int,
    everyHours: j['everyHours'] as int,
    created: DateTime.parse(j['created'] as String),
    log: Map<String, int>.from(j['log'] as Map),
  );
}

List<Habit> defaultHabits() => [
  Habit('code', 'Coding practice', 1),
  Habit('read', 'Reading (pages)', 20, step: 5),
  Habit('move', 'Exercise (minutes)', 30, step: 10, everyHours: 3),
  Habit('water', 'Water (glasses)', 8, everyHours: 1),
];

class HabitsController extends ChangeNotifier {
  HabitsController(List<Habit> initial) : habits = [...initial] {
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => _check());
  }

  final List<Habit> habits;
  void Function(String message)? onReminder;
  late final Timer _timer;
  final _lastReminder = <String, DateTime>{};
  final _started = DateTime.now();
  String _today = dayKey(DateTime.now());

  void change(Habit habit, int delta) {
    final now = DateTime.now();
    final value = habit.amount(now) + delta;
    habit.log[dayKey(now)] = value < 0 ? 0 : value;
    notifyListeners();
  }

  void add(String name, int target, int everyHours) {
    habits.add(
      Habit(
        DateTime.now().microsecondsSinceEpoch.toString(),
        name,
        target,
        everyHours: everyHours,
      ),
    );
    notifyListeners();
  }

  void remove(Habit habit) {
    habits.remove(habit);
    notifyListeners();
  }

  void restore(Habit habit) {
    habits.add(habit);
    notifyListeners();
  }

  /// Percentage of the last 7 days completed, across all habits.
  int get weeklyScore {
    final now = DateTime.now();
    var total = 0, done = 0;
    for (final h in habits) {
      for (var i = 0; i < 7; i++) {
        final d = DateTime(now.year, now.month, now.day - i);
        if (dayKey(d).compareTo(dayKey(h.created)) < 0) continue;
        total++;
        if (h.doneOn(d)) done++;
      }
    }
    return total == 0 ? 0 : (done * 100 / total).round();
  }

  void _check() {
    final now = DateTime.now();
    if (dayKey(now) != _today) {
      _today = dayKey(now);
      notifyListeners();
    }
    if (now.hour < 8 || now.hour >= 22) return; // quiet at night
    final due = <String>[];
    for (final h in habits) {
      if (h.everyHours == 0 || h.doneOn(now)) continue;
      final last = _lastReminder[h.id] ?? _started;
      if (now.difference(last) < Duration(hours: h.everyHours)) continue;
      _lastReminder[h.id] = now;
      due.add('${h.name}: ${h.amount(now)} of ${h.target}');
    }
    if (due.isNotEmpty) onReminder?.call(due.join('\n'));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }
}
