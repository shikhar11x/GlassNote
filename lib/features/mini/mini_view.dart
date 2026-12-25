import 'dart:async';
import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/window_service.dart';
import '../../core/theme/app_theme.dart';
import '../focus/pomodoro_controller.dart';
import '../notes/providers/notes_provider.dart';
import '../notes/widgets/paper.dart';
import '../screentime/screen_time_controller.dart';
import '../screentime/screen_time_screen.dart' show kindColors;
import '../settings/models/app_settings.dart';
import '../tasks/tasks_provider.dart';
import '../timer/timer_screen.dart' show formatDuration;

const _faces = [
  (Icons.schedule, 'TIME', Color(0xFFF2C14E)),
  (Icons.self_improvement, 'FOCUS', Color(0xFFFF7A45)),
  (Icons.task_alt, 'TASKS', Color(0xFF4ADE80)),
  (Icons.sticky_note_2, 'NOTES', Color(0xFFFDE68A)),
  (Icons.bar_chart, 'SCREEN', Color(0xFF60A5FA)),
];

class MiniView extends StatefulWidget {
  const MiniView({
    super.key,
    required this.notes,
    required this.tasks,
    required this.pomodoro,
    required this.screenTime,
    required this.settings,
  });

  final NotesProvider notes;
  final TasksProvider tasks;
  final PomodoroController pomodoro;
  final ScreenTimeController screenTime;
  final ValueNotifier<AppSettings> settings;

  @override
  State<MiniView> createState() => _MiniViewState();
}

class _MiniViewState extends State<MiniView> {
  late final Timer _clock;
  int _page = 0;
  bool _hover = false;

  @override
  void initState() {
    super.initState();
    _clock =
        Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _clock.cancel();
    super.dispose();
  }

  void _go(int step) =>
      setState(() => _page = (_page + step) % _faces.length);

  Map<AppKind, int> _usage() {
    final totals = {for (final k in AppKind.values) k: 0};
    widget.screenTime.usage(DateTime.now()).forEach((app, s) {
      final kind = widget.screenTime.kind(app);
      totals[kind] = totals[kind]! + s;
    });
    return totals;
  }

  List<(double, Color)> _arcs() {
    final color = _faces[_page].$3;
    final p = widget.pomodoro;
    switch (_page) {
      case 0:
        return [(DateTime.now().second / 60, color)];
      case 1:
        return [
          (p.remaining.inMilliseconds / p.total.inMilliseconds, color)
        ];
      case 2:
        final (done, total) = widget.tasks.today;
        return [(total == 0 ? 0 : done / total, color)];
      case 4:
        final usage = _usage();
        final total = max(usage.values.fold(0, (a, b) => a + b), 1);
        return [
          for (final e in usage.entries) (e.value / total, kindColors[e.key]!)
        ];
      default:
        return [(1, color)];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.of(true),
      child: Material(
        type: MaterialType.transparency,
        child: ListenableBuilder(
          listenable: Listenable.merge([
            widget.notes,
            widget.tasks,
            widget.pomodoro,
            widget.screenTime,
            widget.settings,
          ]),
          builder: (context, _) => Center(
            child: FittedBox(
              child: SizedBox.square(dimension: 320, child: _dial()),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dial() {
    final (icon, label, color) = _faces[_page];
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Listener(
        onPointerSignal: (e) {
          // Mouse wheel turns the faces, except over the scrolling lists.
          if (e is PointerScrollEvent && _page != 2 && _page != 3) {
            _go(e.scrollDelta.dy > 0 ? 1 : -1);
          }
        },
        child: GestureDetector(
          onPanStart: (_) => WindowService.startDragging(),
          child: CustomPaint(
            painter: _DialPainter(_arcs()),
            child: Stack(children: [
              Align(
                alignment: const Alignment(0, -0.68),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(icon, size: 18, color: color),
                  Text(label,
                      style: TextStyle(
                          fontSize: 10, letterSpacing: 3, color: color)),
                ]),
              ),
              Center(
                child: SizedBox(
                  width: 204,
                  height: 140,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: KeyedSubtree(
                        key: ValueKey(_page), child: _face(color)),
                  ),
                ),
              ),
              Align(
                alignment: const Alignment(0, 0.64),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  for (var i = 0; i < _faces.length; i++)
                    GestureDetector(
                      onTap: () => setState(() => _page = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: i == _page ? 16 : 6,
                        height: 6,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: i == _page ? color : Colors.white24,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                ]),
              ),
              _control(const Alignment(-0.87, 0), Icons.chevron_left,
                  'Previous', () => _go(-1)),
              _control(const Alignment(0.87, 0), Icons.chevron_right, 'Next',
                  () => _go(1)),
              _control(const Alignment(-0.2, 0.84), Icons.open_in_full,
                  'Open dashboard', WindowService.toggleMini),
              _control(const Alignment(0.2, 0.84), Icons.close,
                  'Hide to tray', WindowService.close),
            ]),
          ),
        ),
      ),
    );
  }

  // Buttons show only while the mouse is on the dial.
  Widget _control(
          Alignment at, IconData icon, String tip, VoidCallback onTap) =>
      Align(
        alignment: at,
        child: AnimatedOpacity(
          opacity: _hover ? 1 : 0,
          duration: const Duration(milliseconds: 180),
          child: IconButton(
            tooltip: tip,
            iconSize: 17,
            visualDensity: VisualDensity.compact,
            icon: Icon(icon),
            onPressed: onTap,
          ),
        ),
      );

  Widget _face(Color color) => switch (_page) {
        0 => _clockFace(),
        1 => _focusFace(color),
        2 => _tasksFace(color),
        3 => _notesFace(),
        _ => _screenFace(),
      };

  Widget _big(String value, String caption, [Widget? action]) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FittedBox(
            child: Text(value,
                style: const TextStyle(
                    fontFamily: 'Segoe UI Variable Display',
                    fontSize: 54,
                    fontWeight: FontWeight.w300)),
          ),
          Text(caption,
              style: const TextStyle(fontSize: 12, color: Colors.white60)),
          ?action,
        ],
      );

  Widget _clockFace() {
    final now = DateTime.now();
    final h24 = widget.settings.value.clock24h;
    final hour = h24 ? now.hour : (now.hour % 12 == 0 ? 12 : now.hour % 12);
    final date = MaterialLocalizations.of(context).formatMediumDate(now);
    return _big(
      '$hour:${now.minute.toString().padLeft(2, '0')}',
      h24 ? date : '${now.hour < 12 ? 'AM' : 'PM'}  •  $date',
    );
  }

  Widget _focusFace(Color color) {
    final p = widget.pomodoro;
    return _big(
      formatDuration(
          Duration(seconds: (p.remaining.inMilliseconds + 999) ~/ 1000)),
      switch (p.phase) {
        Phase.focus => 'Focus session',
        Phase.shortBreak => 'Short break',
        Phase.longBreak => 'Long break',
      },
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        IconButton(
            tooltip: 'Reset',
            icon: const Icon(Icons.replay, size: 18),
            onPressed: p.reset),
        IconButton.filled(
          tooltip: p.running ? 'Pause' : 'Start',
          style: IconButton.styleFrom(backgroundColor: color),
          icon: Icon(p.running ? Icons.pause : Icons.play_arrow),
          onPressed: p.toggle,
        ),
      ]),
    );
  }

  Widget _tasksFace(Color color) {
    final now = DateTime.now();
    final end = DateTime(now.year, now.month, now.day + 1);
    final due = widget.tasks.items
        .where((t) => !t.done && (t.due?.isBefore(end) ?? false))
        .toList();
    if (due.isEmpty) return _big('✓', 'Nothing due today');
    return ListView(children: [
      for (final t in due)
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => widget.tasks.toggle(t),
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: Row(children: [
              Icon(Icons.circle_outlined, size: 18, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Text(t.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13)),
              ),
            ]),
          ),
        ),
    ]);
  }

  Widget _notesFace() {
    final s = widget.settings.value;
    return ListView(children: [
      for (final note in widget.notes.notes.reversed)
        Container(
          key: ValueKey(note.id),
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: paperColor(note.colorValue),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextFormField(
            initialValue: note.content,
            maxLines: 3,
            minLines: 1,
            cursorColor: ink,
            style: const TextStyle(color: ink, fontSize: 13),
            decoration: InputDecoration(
              isCollapsed: true,
              filled: false,
              border: InputBorder.none,
              hintText: note.title.isEmpty ? 'Write a note' : note.title,
              hintStyle: const TextStyle(color: Colors.black45),
            ),
            onChanged: (v) => widget.notes.edit(note.id, content: v),
          ),
        ),
      TextButton.icon(
        icon: const Icon(Icons.add, size: 16),
        label: const Text('New note'),
        onPressed: () => widget.notes.add(
            color: s.noteColor,
            width: s.noteWidth,
            height: s.noteHeight),
      ),
    ]);
  }

  Widget _screenFace() {
    final usage = _usage();
    String time(int s) => s >= 3600
        ? '${s ~/ 3600}h ${s % 3600 ~/ 60}m'
        : '${s ~/ 60}m';
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(time(usage.values.fold(0, (a, b) => a + b)),
          style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w300)),
      for (final e in usage.entries)
        Text('${e.key.name}  ${time(e.value)}',
            style: TextStyle(fontSize: 12, color: kindColors[e.key])),
    ]);
  }
}

class _DialPainter extends CustomPainter {
  const _DialPainter(this.arcs);
  final List<(double, Color)> arcs;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2;
    canvas.drawCircle(
      center,
      r - 1,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFF262A36), Color(0xFF07080B)],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );

    final tick = Paint()..strokeCap = StrokeCap.round;
    for (var i = 0; i < 60; i++) {
      final angle = i * pi / 30;
      final direction = Offset(cos(angle), sin(angle));
      final major = i % 5 == 0;
      tick
        ..strokeWidth = major ? 2 : 1
        ..color = major ? Colors.white38 : Colors.white12;
      canvas.drawLine(center + direction * (r - (major ? 27 : 24)),
          center + direction * (r - 19), tick);
    }

    final rect = Rect.fromCircle(center: center, radius: r - 9);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..color = Colors.white10;
    canvas.drawCircle(center, r - 9, ring);

    var start = -pi / 2;
    for (final (fraction, color) in arcs) {
      final sweep = 2 * pi * fraction.clamp(0.0, 1.0);
      if (sweep > 0) {
        final glow = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9
          ..color = color.withValues(alpha: 0.45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
        canvas.drawArc(rect, start, sweep, false, glow);
        canvas.drawArc(rect, start, sweep, false, ring..color = color);
      }
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DialPainter old) => true;
}