import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'task_model.dart';

class TasksProvider extends ChangeNotifier {
  TasksProvider(List<TaskItem> initial) : items = [...initial] {
    _timer = Timer.periodic(const Duration(seconds: 20), (_) => _check());
  }

  final List<TaskItem> items;
  void Function(List<TaskItem>)? onReminder;
  late final Timer _timer;
  int _day = DateTime.now().day;

  void _check() {
    final now = DateTime.now();
    final ready = items
        .where(
          (t) => t.remind && !t.reminded && !t.done && !t.due!.isAfter(now),
        )
        .toList();
    for (final task in ready) {
      task.reminded = true;
    }
    if (ready.isNotEmpty || now.day != _day) {
      _day = now.day;
      notifyListeners();
    }
    if (ready.isNotEmpty) onReminder?.call(ready);
  }

  /// (completed, total) for today, including overdue tasks.
  (int, int) get today {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day + 1);
    final done = items
        .where((t) => t.done && !t.completedAt!.isBefore(start))
        .length;
    final open = items
        .where((t) => !t.done && t.due != null && t.due!.isBefore(end))
        .length;
    return (done, done + open);
  }

  void save(TaskItem task) {
    final i = items.indexWhere((t) => t.id == task.id);
    i < 0 ? items.add(task) : items[i] = task;
    notifyListeners();
  }

  void remove(TaskItem task) {
    items.removeWhere((t) => t.id == task.id);
    notifyListeners();
  }

  void toggle(TaskItem task) {
    if (task.done) {
      task.completedAt = null;
      items.removeWhere((t) => t.id == task.nextId && !t.done);
      task.nextId = null;
    } else {
      task.completedAt = DateTime.now();
      if (task.repeat != TaskRepeat.none && task.due != null) {
        final id = DateTime.now().microsecondsSinceEpoch.toString();
        task.nextId = id;
        items.add(
          TaskItem(
            id: id,
            title: task.title,
            priority: task.priority,
            category: task.category,
            repeat: task.repeat,
            due: _nextDue(task),
            monthDay: task.monthDay,
            remind: task.remind,
          ),
        );
      }
    }
    notifyListeners();
  }

  DateTime _nextDue(TaskItem task) {
    var d = task.due!;
    do {
      if (task.repeat == TaskRepeat.monthly) {
        final last = DateTime(d.year, d.month + 2, 0).day;
        d = DateTime(
          d.year,
          d.month + 1,
          min(task.monthDay ?? d.day, last),
          d.hour,
          d.minute,
        );
      } else {
        final step = task.repeat == TaskRepeat.weekly ? 7 : 1;
        d = DateTime(d.year, d.month, d.day + step, d.hour, d.minute);
      }
    } while (!d.isAfter(DateTime.now()));
    return d;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }
}
