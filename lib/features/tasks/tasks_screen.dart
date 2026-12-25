import 'package:material_ui/material_ui.dart';

import '../calendar/calendar_event.dart';
import 'task_editor.dart';
import 'task_model.dart';
import 'tasks_provider.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key, required this.tasks, required this.events});
  final TasksProvider tasks;
  final ValueNotifier<List<CalendarEvent>> events;

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  int _view = 0; // 0 all, 1 open, 2 done
  String _category = 'All';
  bool _byDue = false;

  Future<void> _edit([TaskItem? task]) async {
    final result = await editTask(context, task);
    if (result != null) widget.tasks.save(result);
  }

  void _delete(TaskItem task) {
    widget.tasks.remove(task);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Task deleted'),
        persist: false,
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => widget.tasks.save(task),
        ),
      ),
    );
  }

  Widget _box(Widget child) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Material(type: MaterialType.transparency, child: child),
    );
  }

  TextStyle get _muted => TextStyle(
    fontSize: 12,
    color: Theme.of(context).colorScheme.onSurfaceVariant,
  );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.tasks, widget.events]),
      builder: (context, _) => LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth - 32;
          final side = width >= 760;
          final columns = width >= 600 ? 4 : 2;
          final cardWidth = (width - 12 * (columns - 1)) / columns;
          final now = DateTime.now();
          final all = widget.tasks.items;
          final done = all.where((t) => t.done).length;
          final week = all
              .where((t) => t.done && now.difference(t.completedAt!).inDays < 7)
              .length;
          final overdue = all
              .where((t) => !t.done && (t.due?.isBefore(now) ?? false))
              .length;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final (label, value, note) in [
                    ('Total', all.length, 'All your tasks'),
                    ('Completed', done, '$week in the last 7 days'),
                    ('Open', all.length - done, 'Still to do'),
                    ('Overdue', overdue, 'Past the due time'),
                  ])
                    SizedBox(
                      width: cardWidth,
                      child: _box(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(label, style: _muted),
                            Text(
                              '$value',
                              style: const TextStyle(fontSize: 28),
                            ),
                            Text(note, style: _muted),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (side)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _table()),
                    const SizedBox(width: 12),
                    SizedBox(width: 220, child: _schedule()),
                  ],
                )
              else ...[
                _table(),
                const SizedBox(height: 12),
                _schedule(),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _menu<T>(
    IconData icon,
    String label,
    List<(T, String)> options,
    ValueChanged<T> onSelected,
  ) => PopupMenuButton<T>(
    tooltip: label,
    onSelected: onSelected,
    itemBuilder: (_) => [
      for (final (value, text) in options)
        PopupMenuItem(value: value, child: Text(text)),
    ],
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [Icon(icon, size: 16), const SizedBox(width: 6), Text(label)],
      ),
    ),
  );

  Widget _table() {
    final list =
        widget.tasks.items
            .where((t) => _view == 0 || t.done == (_view == 2))
            .where((t) => _category == 'All' || t.category == _category)
            .toList()
          ..sort((a, b) {
            if (a.done != b.done) return a.done ? 1 : -1;
            if (!_byDue && a.priority != b.priority) {
              return a.priority.index - b.priority.index;
            }
            return (a.due ?? DateTime(9999)).compareTo(b.due ?? DateTime(9999));
          });

    return _box(
      LayoutBuilder(
        builder: (context, box) {
          final roomy = box.maxWidth >= 500;
          return Column(
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: 0, label: Text('All')),
                      ButtonSegment(value: 1, label: Text('Open')),
                      ButtonSegment(value: 2, label: Text('Done')),
                    ],
                    selected: {_view},
                    onSelectionChanged: (v) => setState(() => _view = v.first),
                  ),
                  _menu(
                    Icons.filter_list,
                    _category == 'All' ? 'Filter' : _category,
                    [
                      for (final c in ['All', ...taskCategories]) (c, c),
                    ],
                    (c) => setState(() => _category = c),
                  ),
                  _menu(
                    Icons.swap_vert,
                    _byDue ? 'Due date' : 'Priority',
                    const [(false, 'Priority'), (true, 'Due date')],
                    (v) => setState(() => _byDue = v),
                  ),
                  FilledButton.icon(
                    onPressed: _edit,
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Add task'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (list.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('No tasks here yet'),
                ),
              for (final t in list) _row(t, roomy),
            ],
          );
        },
      ),
    );
  }

  Widget _row(TaskItem t, bool roomy) {
    final cs = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final due = t.due;
    final (status, color) = t.done
        ? ('Done', const Color(0xFF4F7F5C))
        : due == null
        ? ('No date', const Color(0xFF606060))
        : due.isBefore(now)
        ? ('Overdue', const Color(0xFFA8553F))
        : DateUtils.isSameDay(due, now)
        ? ('Today', const Color(0xFF8A6A1F))
        : ('Upcoming', const Color(0xFF6F4A7A));

    return Container(
      key: ValueKey(t.id),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: Row(
        children: [
          Checkbox(value: t.done, onChanged: (_) => widget.tasks.toggle(t)),
          Expanded(
            flex: 3,
            child: Text(
              t.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13),
            ),
          ),
          SizedBox(
            width: 84,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 3),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                status,
                style: const TextStyle(fontSize: 11, color: Colors.white),
              ),
            ),
          ),
          if (roomy) ...[
            Expanded(
              flex: 2,
              child: Text(
                t.category,
                textAlign: TextAlign.center,
                style: _muted,
              ),
            ),
            SizedBox(
              width: 80,
              child: Text(
                due == null
                    ? ''
                    : MaterialLocalizations.of(context)
                          .formatShortMonthDay(due),
                style: _muted,
              ),
            ),
          ],
          PopupMenuButton<bool>(
            tooltip: 'Task menu',
            icon: const Icon(Icons.more_vert, size: 18),
            onSelected: (edit) => edit ? _edit(t) : _delete(t),
            itemBuilder: (_) => const [
              PopupMenuItem(value: true, child: Text('Edit')),
              PopupMenuItem(value: false, child: Text('Delete')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _schedule() {
    final now = DateTime.now();
    final events = widget.events.value.where(
      (e) => DateUtils.isSameDay(e.date, now),
    );
    final due =
        widget.tasks.items
            .where((t) => DateUtils.isSameDay(t.due, now))
            .toList()
          ..sort((a, b) => a.due!.compareTo(b.due!));

    return _box(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Today's schedule", style: TextStyle(fontSize: 15)),
          Text(
            MaterialLocalizations.of(context).formatFullDate(now),
            style: _muted,
          ),
          const SizedBox(height: 8),
          if (events.isEmpty && due.isEmpty)
            const Text('Nothing planned today'),
          for (final e in events)
            ListTile(
              dense: true,
              title: Text(e.title),
              subtitle: Text(e.type.label),
              trailing: Icon(Icons.circle, size: 10, color: e.type.color),
            ),
          for (final t in due)
            CheckboxListTile(
              dense: true,
              checkboxShape: const CircleBorder(),
              value: t.done,
              title: Text(t.title),
              subtitle: Text(
                MaterialLocalizations.of(context)
                    .formatTimeOfDay(TimeOfDay.fromDateTime(t.due!)),
              ),
              onChanged: (_) => widget.tasks.toggle(t),
            ),
        ],
      ),
    );
  }
}
