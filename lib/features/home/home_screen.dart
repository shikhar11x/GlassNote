import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../calendar/calendar_event.dart';
import '../settings/models/app_settings.dart';
import '../tasks/tasks_provider.dart';
import '../timer/timer_controller.dart';
import 'goals_controller.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.goals,
    required this.tasks,
    required this.timer,
    required this.events,
    required this.settings,
    required this.onOpen,
  });

  final GoalsController goals;
  final TasksProvider tasks;
  final TimerController timer;
  final ValueNotifier<List<CalendarEvent>> events;
  final ValueNotifier<AppSettings> settings;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([goals, tasks, timer, events, settings]),
      builder: (context, _) => LayoutBuilder(
        builder: (context, box) {
          final now = DateTime.now();
          final today = DateUtils.dateOnly(now);
          final yesterday = DateTime(now.year, now.month, now.day - 1);
          final half = box.maxWidth >= 560
              ? (box.maxWidth - 36) / 2
              : box.maxWidth - 24;
          final target = settings.value.goalMin;
          final score = goals.score(today, timer, target);
          final hello = now.hour < 12
              ? 'Good morning'
              : now.hour < 17
              ? 'Good afternoon'
              : 'Good evening';
          int finished(DateTime d) => tasks.items
              .where((t) => DateUtils.isSameDay(t.completedAt, d))
              .length;
          final open = tasks.items.where((t) => !t.done).toList()
            ..sort(
              (a, b) =>
                  (a.due ?? DateTime(9999)).compareTo(b.due ?? DateTime(9999)),
            );
          final coming =
              events.value.where((e) => !e.date.isBefore(today)).toList()
                ..sort((a, b) => a.date.compareTo(b.date));

          return SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                DashCard(
                  width: box.maxWidth - 24,
                  title: hello,
                  child: Row(
                    children: [
                      SizedBox.square(
                        dimension: 72,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CircularProgressIndicator(
                              value: score / 100,
                              strokeWidth: 8,
                              strokeCap: StrokeCap.round,
                              backgroundColor: Colors.grey.withValues(
                                alpha: 0.2,
                              ),
                            ),
                            Center(
                              child: Text(
                                '$score',
                                style: const TextStyle(fontSize: 22),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          'Score ${goals.score(yesterday, timer, target)} yesterday, $score today\n'
                          'Goals ${goals.done(yesterday)} → ${goals.done(today)}\n'
                          'Focus ${goals.focusMinutes(yesterday, timer)} → ${goals.focusMinutes(today, timer)} min\n'
                          'Tasks ${finished(yesterday)} → ${finished(today)}',
                          style: const TextStyle(height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
                DashCard(
                  width: half,
                  title: 'Top 3 goals',
                  child: _GoalList(goals),
                ),
                DashCard(
                  width: half,
                  title: 'Next tasks',
                  action: TextButton(
                    onPressed: () => onOpen(2),
                    child: const Text('See all'),
                  ),
                  child: Column(
                    children: [
                      if (open.isEmpty) const Text('No open tasks'),
                      for (final t in open.take(3))
                        CheckboxListTile(
                          dense: true,
                          value: false,
                          title: Text(t.title),
                          subtitle: Text(t.category),
                          onChanged: (_) => tasks.toggle(t),
                        ),
                    ],
                  ),
                ),
                DashCard(
                  width: half,
                  title: 'Focus, last 7 days',
                  child: _week(now, target),
                ),
                DashCard(
                  width: half,
                  title: 'Coming up',
                  action: TextButton(
                    onPressed: () => onOpen(5),
                    child: const Text('Calendar'),
                  ),
                  child: Column(
                    children: [
                      if (coming.isEmpty) const Text('No dates added yet'),
                      for (final e in coming.take(3))
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: e.type.color,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Text(
                            '${e.title}, ${MaterialLocalizations.of(context).formatShortMonthDay(e.date)}',
                            style: const TextStyle(color: Colors.black),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _week(DateTime now, int target) {
    return SizedBox(
      height: 130,
      child: Row(
        children: [
          for (var i = 6; i >= 0; i--)
            Expanded(
              child: Builder(
                builder: (context) {
                  final day = DateTime(now.year, now.month, now.day - i);
                  final minutes = goals.focusMinutes(day, timer);
                  return Tooltip(
                    message: '$minutes min',
                    child: Column(
                      children: [
                        Expanded(
                          child: Container(
                            width: 18,
                            alignment: Alignment.bottomCenter,
                            decoration: BoxDecoration(
                              color: Colors.grey.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: FractionallySizedBox(
                              heightFactor: min(minutes / target, 1),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: i == 0
                                      ? AppColors.orange
                                      : AppColors.green,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Text(
                          '${day.day}',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class DashCard extends StatelessWidget {
  const DashCard({
    super.key,
    required this.width,
    required this.title,
    required this.child,
    this.action,
  });

  final double width;
  final String title;
  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).colorScheme.onSurface;
    return Container(
      width: width,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ink.withValues(alpha: 0.09), ink.withValues(alpha: 0.03)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ink.withValues(alpha: 0.09)),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                ?action,
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _GoalList extends StatefulWidget {
  const _GoalList(this.goals);
  final GoalsController goals;

  @override
  State<_GoalList> createState() => _GoalListState();
}

class _GoalListState extends State<_GoalList> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _review() async {
    var text = widget.goals.review;
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Review today'),
        content: TextFormField(
          initialValue: text,
          maxLines: 4,
          autofocus: true,
          onChanged: (v) => text = v,
          decoration: const InputDecoration(
            hintText: 'What went well? What moves to tomorrow?',
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context, text),
            child: const Text('Save review'),
          ),
        ],
      ),
    );
    if (result != null) widget.goals.setReview(result);
  }

  @override
  Widget build(BuildContext context) {
    final list = widget.goals.goals(DateTime.now());
    return Column(
      children: [
        for (var i = 0; i < list.length; i++)
          CheckboxListTile(
            dense: true,
            controlAffinity: ListTileControlAffinity.leading,
            value: list[i]['d'] as bool,
            title: Text(list[i]['t'] as String),
            onChanged: (_) => widget.goals.toggle(i),
            secondary: IconButton(
              tooltip: 'Remove goal',
              icon: const Icon(Icons.close, size: 16),
              onPressed: () => widget.goals.remove(i),
            ),
          ),
        if (list.length < 3)
          TextField(
            controller: _input,
            decoration: InputDecoration(
              hintText: 'Goal ${list.length + 1}, press Enter',
            ),
            onSubmitted: (v) {
              widget.goals.add(v);
              _input.clear();
            },
          ),
        TextButton(onPressed: _review, child: const Text('Review today')),
      ],
    );
  }
}
