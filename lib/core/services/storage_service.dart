import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../../features/notes/models/note_model.dart';
import '../../features/settings/models/app_settings.dart';
import '../../features/tasks/task_model.dart';
import '../../features/timer/timer_controller.dart';
import '../../features/calendar/calendar_event.dart';
import '../../features/habits/habits_controller.dart';
import '../../features/planner/study_controller.dart';
import '../../features/flashcards/cards_controller.dart';

// import '../../features/screentime/screen_time_controller.dart';

class StorageService {
  late final File _file;
  List<NoteModel> notes = [];
  List<TaskItem> tasks = [];
  List<StudySession> sessions = [];
  Map<String, dynamic> days = {};
  List<Habit> habits = defaultHabits();
  List<Subject> subjects = [];
  List<Deck> decks = [];
  Map<String, dynamic> wellness = {};
  Map<String, dynamic> screen = {};
  Map<String, dynamic> mini = {};
  Rect? windowBounds;
  final settings = ValueNotifier(const AppSettings());
  final events = ValueNotifier<List<CalendarEvent>>([]);

  Timer? _timer;
  Future<void> _pending = Future.value();
  bool _dirty = false;
  bool _canSave = true;

  Future<void> load() async {
    final folder = Directory('${Platform.environment['APPDATA']}\\GlassNote');
    _file = File('${folder.path}\\notes.json');
    settings.addListener(_schedule);
    events.addListener(_schedule);
    try {
      await folder.create(recursive: true);
      if (!await _file.exists()) return;
      final bytes = await _file.readAsBytes();
      try {
        final data = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
        settings.value = AppSettings.fromJson(
          data['settings'] as Map<String, dynamic>? ?? {},
        );
        notes = [
          for (final item in data['notes'] as List)
            NoteModel.fromJson(item as Map<String, dynamic>),
        ];
        tasks = [
          for (final item in data['tasks'] as List? ?? [])
            TaskItem.fromJson(item as Map<String, dynamic>),
        ];
        sessions = [
          for (final item in data['sessions'] as List? ?? [])
            StudySession.fromJson(item as Map<String, dynamic>),
        ];
        events.value = [
          for (final item in data['events'] as List? ?? [])
            CalendarEvent.fromJson(item as Map<String, dynamic>),
        ];
        days = data['days'] as Map<String, dynamic>? ?? {};
        if (data['habits'] case final List saved) {
          habits = [
            for (final item in saved)
              Habit.fromJson(item as Map<String, dynamic>),
          ];
        }
        subjects = [
          for (final item in data['subjects'] as List? ?? [])
            Subject.fromJson(item as Map<String, dynamic>),
        ];
        decks = [
          for (final item in data['decks'] as List? ?? [])
            Deck.fromJson(item as Map<String, dynamic>),
        ];
        wellness = data['wellness'] as Map<String, dynamic>? ?? {};
        screen = data['screen'] as Map<String, dynamic>? ?? {};
        mini = data['mini'] as Map<String, dynamic>? ?? {};
        final w = (data['window'] as List?)?.cast<num>();
        if (w != null) {
          windowBounds = Rect.fromLTWH(
            w[0].toDouble(),
            w[1].toDouble(),
            w[2].toDouble(),
            w[3].toDouble(),
          );
        }
      } catch (error) {
        // Keep the damaged file for recovery instead of overwriting it.
        final stamp = DateTime.now().millisecondsSinceEpoch;
        await _file.rename('${_file.path}.corrupt-$stamp');
        notes = [];
        tasks = [];
        sessions = [];
        events.value = [];
        days = {};
        habits = defaultHabits();
        subjects = [];
        decks = [];
        wellness = {};
        screen = {};
        mini = {};
        debugPrint('Damaged notes file set aside: $error');
      }
    } on FileSystemException catch (error) {
      _canSave = false; // never overwrite a file we could not read
      debugPrint('Saving disabled: $error');
    }
  }

  void saveNotes(List<NoteModel> value) {
    notes = value;
    _schedule();
  }

  void saveTasks(List<TaskItem> value) {
    tasks = value;
    _schedule();
  }

  void saveSessions(List<StudySession> value) {
    sessions = value;
    _schedule();
  }

  void saveDays(Map<String, dynamic> value) {
    days = value;
    _schedule();
  }

  void saveHabits(List<Habit> value) {
    habits = value;
    _schedule();
  }

  void saveSubjects(List<Subject> value) {
    subjects = value;
    _schedule();
  }

  void saveDecks(List<Deck> value) {
    decks = value;
    _schedule();
  }

  void saveWellness(Map<String, dynamic> value) {
    wellness = value;
    _schedule();
  }

  void saveScreen(Map<String, dynamic> value) {
    screen = value;
    _schedule();
  }

  void saveMini(Map<String, dynamic> value) {
    mini = value;
    _schedule();
  }

  void saveWindow(Rect value) {
    windowBounds = value;
    _schedule();
  }

  // Writes at most twice a second, even during continuous typing.
  void _schedule() {
    _dirty = true;
    _timer ??= Timer(Duration(milliseconds: settings.value.saveDelayMs), flush);
  }

  Future<void> flush() {
    _timer?.cancel();
    _timer = null;
    return _pending = _pending.then((_) => _write());
  }

  Future<void> _write() async {
    if (!_dirty || !_canSave) return;
    _dirty = false;
    final window = windowBounds;
    try {
      final json = jsonEncode({
        'settings': settings.value.toJson(),
        'notes': [for (final note in notes) note.toJson()],
        'tasks': [for (final task in tasks) task.toJson()],
        'sessions': [for (final s in sessions) s.toJson()],
        'events': [for (final e in events.value) e.toJson()],
        'days': days,
        'habits': [for (final h in habits) h.toJson()],
        'subjects': [for (final s in subjects) s.toJson()],
        'decks': [for (final d in decks) d.toJson()],
        'wellness': wellness,
        'screen': screen,
        'mini': mini,
        if (window != null)
          'window': [window.left, window.top, window.width, window.height],
      });
      // Write a temporary file, then swap it in, so a crash part-way
      // through does not leave a half-written notes file.
      final temp = File('${_file.path}.tmp');
      await temp.writeAsString(json, flush: true);
      await temp.rename(_file.path);
    } catch (error) {
      _dirty = true;
      debugPrint('Save failed: $error');
    }
  }
}
