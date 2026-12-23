import 'package:flutter/foundation.dart';

import '../habits/habits_controller.dart' show dayKey;

class StudyItem {
  StudyItem(this.name, {this.done = false, this.due});

  final String name;
  bool done;
  final DateTime? due;

  Map<String, dynamic> toJson() => {
    'name': name,
    'done': done,
    'due': due?.toIso8601String(),
  };

  factory StudyItem.fromJson(Map<String, dynamic> j) => StudyItem(
    j['name'] as String,
    done: j['done'] as bool,
    due: DateTime.tryParse(j['due'] as String? ?? ''),
  );
}

class Subject {
  Subject(
    this.id,
    this.name,
    this.targetMin,
    this.weekdays, {
    List<StudyItem>? chapters,
    List<StudyItem>? assignments,
    Map<String, int>? log,
  }) : chapters = chapters ?? [],
       assignments = assignments ?? [],
       log = log ?? {};

  final String id;
  String name;
  int targetMin;
  Set<int> weekdays; // 1 = Monday
  final List<StudyItem> chapters, assignments;
  final Map<String, int> log; // date -> minutes studied

  int get today => log[dayKey(DateTime.now())] ?? 0;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'targetMin': targetMin,
    'weekdays': weekdays.toList(),
    'chapters': [for (final c in chapters) c.toJson()],
    'assignments': [for (final a in assignments) a.toJson()],
    'log': log,
  };

  factory Subject.fromJson(Map<String, dynamic> j) {
    List<StudyItem> items(String key) => [
      for (final item in j[key] as List)
        StudyItem.fromJson(item as Map<String, dynamic>),
    ];
    return Subject(
      j['id'] as String,
      j['name'] as String,
      j['targetMin'] as int,
      (j['weekdays'] as List).cast<int>().toSet(),
      chapters: items('chapters'),
      assignments: items('assignments'),
      log: Map<String, int>.from(j['log'] as Map),
    );
  }
}

class StudyController extends ChangeNotifier {
  StudyController(List<Subject> initial) : subjects = [...initial];

  final List<Subject> subjects;

  /// Call after changing a subject, so the screen updates and saves.
  void update([VoidCallback? change]) {
    change?.call();
    notifyListeners();
  }

  void logMinutes(Subject s, int delta) => update(() {
    final value = s.today + delta;
    s.log[dayKey(DateTime.now())] = value < 0 ? 0 : value;
  });
}
