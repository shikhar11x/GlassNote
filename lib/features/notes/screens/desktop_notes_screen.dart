import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/window_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/custom_icon_button.dart';
import '../../../shared/widgets/glass_container.dart';
import '../../../shared/widgets/nav_tabs.dart';
import '../../../shared/widgets/page_frame.dart';
import '../../calendar/calendar_screen.dart';
import '../../clock/clock_screen.dart';
import '../../focus/focus_screen.dart';
import '../../focus/pomodoro_controller.dart';
import '../../home/goals_controller.dart';
import '../../home/home_screen.dart';
import '../../habits/habits_controller.dart';
import '../../habits/habits_screen.dart';
import '../../flashcards/cards_controller.dart';
import '../../flashcards/cards_screen.dart';
import '../../planner/planner_screen.dart';
import '../../planner/study_controller.dart';
import '../../screentime/screen_time_controller.dart';
import '../../screentime/screen_time_screen.dart';
import '../../settings/widgets/settings_panel.dart';
import '../../tasks/tasks_provider.dart';
import '../../tasks/tasks_screen.dart';
import '../../timer/timer_controller.dart';
import '../../timer/timer_screen.dart';
import '../../wellness/wellness_controller.dart';
import '../../wellness/wellness_screen.dart';
import '../providers/notes_provider.dart';
import '../widgets/sticky_note_card.dart';

class DesktopNotesScreen extends StatefulWidget {
  const DesktopNotesScreen({super.key, required this.storage});

  final StorageService storage;

  @override
  State<DesktopNotesScreen> createState() => _DesktopNotesScreenState();
}

class _DesktopNotesScreenState extends State<DesktopNotesScreen> {
  late final NotesProvider _notes;
  late final TasksProvider _tasks;
  late final TimerController _timer;
  late final PomodoroController _pomodoro;
  late final GoalsController _goals;
  late final HabitsController _habits;
  late final StudyController _study;
  late final CardsController _cards;
  late final WellnessController _wellness;
  late final ScreenTimeController _screenTime;
  bool _habitAlertOpen = false;
  bool _wellnessAlertOpen = false;
  bool _showSettings = false;
  int _page = 6; // 0 notes, 1 clock, 2 tasks, 3 timer, 4 focus, 5 calendar, 6 home, 7 habits

  @override
  void initState() {
    super.initState();
    _notes = NotesProvider(widget.storage.notes);
    _notes.addListener(() => widget.storage.saveNotes(_notes.notes));
    _tasks = TasksProvider(widget.storage.tasks);
    _tasks.addListener(() => widget.storage.saveTasks(_tasks.items));
    _tasks.onReminder = (due) =>
        _alert('Task reminder', due.map((t) => t.title).join('\n'));
    _timer = TimerController(widget.storage.sessions);
    _timer.onSessionsChanged = widget.storage.saveSessions;
    _timer.onCountdownDone = () =>
        _alert('Time is up', 'Your countdown has finished.');
    _pomodoro = PomodoroController(widget.storage.settings, _timer);
    _pomodoro.onDone = _alert;
    _goals = GoalsController(widget.storage.days);
    _goals.addListener(() => widget.storage.saveDays(_goals.days));
    _habits = HabitsController(widget.storage.habits);
    _habits.addListener(() => widget.storage.saveHabits(_habits.habits));
    _habits.onReminder = (message) async {
      if (_habitAlertOpen) return;
      _habitAlertOpen = true;
      await _alert('Habit reminder', message);
      _habitAlertOpen = false;
    };
    _study = StudyController(widget.storage.subjects);
    _study.addListener(() => widget.storage.saveSubjects(_study.subjects));
    _cards = CardsController(widget.storage.decks);
    _cards.addListener(() => widget.storage.saveDecks(_cards.decks));
    _cards.onReminder = (message) => _alert('Revision reminder', message);
    _wellness = WellnessController(widget.storage.wellness);
    _wellness.onChanged = () =>
        widget.storage.saveWellness(_wellness.intervals);
    _wellness.onReminder = (message) async {
      if (_wellnessAlertOpen) return;
      _wellnessAlertOpen = true;
      await _alert('Time for a break', message);
      _wellnessAlertOpen = false;
    };
    _screenTime = ScreenTimeController(widget.storage.screen);
    _screenTime.onSave = () => widget.storage.saveScreen(_screenTime.data);
  }

  @override
  void dispose() {
    _notes.dispose();
    _tasks.dispose();
    _pomodoro.dispose();
    _timer.dispose();
    _goals.dispose();
    _habits.dispose();
    _study.dispose();
    _cards.dispose();
    _wellness.dispose();
    _screenTime.dispose();
    super.dispose();
  }

  Future<void> _alert(String title, String message) async {
    await WindowService.show();
    await SystemSound.play(SystemSoundType.alert);
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _delete(String id) {
    final removed = _notes.delete(id);
    if (removed == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Note deleted'),
          duration: const Duration(seconds: 4),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => _notes.restore(removed),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.storage;
    return Scaffold(
      body: GlassContainer(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => Row(
                  children: [
                    NavTabs(
                      index: _showSettings ? -1 : _page,
                      wide: box.maxWidth >= 700,
                      onChanged: (v) => setState(() {
                        _page = v;
                        _showSettings = false;
                      }),
                    ),
                    Expanded(
                      child: PageFrame(
                        page: _showSettings ? -1 : _page,
                        child: _showSettings
                            ? SettingsPanel(settings: s.settings)
                            : switch (_page) {
                                0 => _buildCanvas(),
                                1 => ClockScreen(settings: s.settings),
                                2 => TasksScreen(tasks: _tasks),
                                3 => TimerScreen(timer: _timer),
                                4 => FocusScreen(pomodoro: _pomodoro),
                                5 => CalendarScreen(
                                  events: s.events,
                                  tasks: _tasks,
                                ),
                                7 => HabitsScreen(controller: _habits),
                                8 => PlannerScreen(study: _study),
                                9 => CardsScreen(controller: _cards),
                                10 => WellnessScreen(controller: _wellness),
                                12 => ScreenTimeScreen(controller: _screenTime),
                                _ => HomeScreen(
                                  goals: _goals,
                                  tasks: _tasks,
                                  timer: _timer,
                                  events: s.events,
                                  settings: s.settings,
                                  onOpen: (v) => setState(() => _page = v),
                                ),
                              },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCanvas() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bounds = constraints.biggest;
        return ListenableBuilder(
          listenable: _notes,
          builder: (context, _) {
            if (_notes.notes.isEmpty) {
              return const Center(
                child: Text(
                  'Select + to write your first note',
                  style: TextStyle(color: AppColors.muted),
                ),
              );
            }
            return Stack(
              children: [
                for (final note in _notes.notes)
                  Positioned.fromRect(
                    key: ValueKey(note.id),
                    rect: NotesProvider.fit(note, bounds),
                    child: Listener(
                      onPointerDown: (_) => _notes.bringToFront(note.id),
                      child: StickyNoteCard(
                        note: note,
                        onTitleChanged: (value) =>
                            _notes.edit(note.id, title: value),
                        onContentChanged: (value) =>
                            _notes.edit(note.id, content: value),
                        onMove: (delta) => _notes.move(note.id, delta, bounds),
                        onResize: (delta) =>
                            _notes.resize(note.id, delta, bounds),
                        onTogglePin: () => _notes.togglePin(note.id),
                        onToggleCollapsed: () =>
                            _notes.toggleCollapsed(note.id),
                        onDuplicate: () => _notes.duplicate(note.id),
                        onColorSelected: (color) =>
                            _notes.setColor(note.id, color),
                        onDelete: () => _delete(note.id),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: AppConstants.headerHeight,
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: (_) => WindowService.startDragging(),
              child: const SizedBox.expand(
                child: Padding(
                  padding: EdgeInsets.only(left: AppConstants.spacing),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      AppConstants.appName,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          CustomIconButton(
            icon: Icons.add,
            tooltip: 'Add note',
            onPressed: () {
              final s = widget.storage.settings.value;
              setState(() {
                _showSettings = false;
                _page = 0;
              });
              _notes.add(
                color: s.noteColor,
                width: s.noteWidth,
                height: s.noteHeight,
              );
            },
          ),
          CustomIconButton(
            icon: Icons.settings_outlined,
            tooltip: 'Settings',
            active: _showSettings,
            onPressed: () => setState(() => _showSettings = !_showSettings),
          ),
          const CustomIconButton(
            icon: Icons.remove,
            tooltip: 'Minimize',
            onPressed: WindowService.minimize,
          ),
          const CustomIconButton(
            icon: Icons.close,
            tooltip: 'Hide to tray',
            onPressed: WindowService.close,
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}
