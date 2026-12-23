import 'package:material_ui/material_ui.dart';

import 'task_editor.dart';
import 'task_model.dart';
import 'tasks_provider.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key, required this.tasks});
  final TasksProvider tasks;

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  String _filter = 'All';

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

  int _compare(TaskItem a, TaskItem b) {
    if (a.done != b.done) return a.done ? 1 : -1;
    if (a.priority != b.priority) return a.priority.index - b.priority.index;
    return (a.due ?? DateTime(9999)).compareTo(b.due ?? DateTime(9999));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.tasks,
      builder: (context, _) {
        final (done, total) = widget.tasks.today;
        final list =
            widget.tasks.items
                .where((t) => _filter == 'All' || t.category == _filter)
                .toList()
              ..sort(_compare);

        return Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(
                total == 0
                    ? 'Nothing due today'
                    : '$done of $total done today '
                          '(${(done * 100 / total).round()}%)',
              ),
              const SizedBox(height: 6),
              LinearProgressIndicator(value: total == 0 ? 0 : done / total),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                children: [
                  for (final name in ['All', ...taskCategories])
                    ChoiceChip(
                      label: Text(name),
                      selected: _filter == name,
                      onSelected: (_) => setState(() => _filter = name),
                    ),
                ],
              ),
              Expanded(
                child: list.isEmpty
                    ? const Center(child: Text('No tasks here yet'))
                    : ListView(
                        children: [
                          for (final t in list)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: _tile(t),
                            ),
                        ],
                      ),
              ),
              FilledButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Add task'),
                onPressed: _edit,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _tile(TaskItem task) {
    final words = MaterialLocalizations.of(context);
    final due = task.due;
    final overdue = !task.done && due != null && due.isBefore(DateTime.now());
    final color = switch (task.priority) {
      TaskPriority.high => Colors.redAccent,
      TaskPriority.medium => Colors.orange,
      TaskPriority.low => Colors.green,
    };

    return ListTile(
      key: ValueKey(task.id),
      leading: Checkbox(
        value: task.done,
        side: BorderSide(color: color, width: 2),
        onChanged: (_) => widget.tasks.toggle(task),
      ),
      title: Text(
        task.title,
        style: TextStyle(
          decoration: task.done ? TextDecoration.lineThrough : null,
        ),
      ),
      subtitle: Text(
        [
          task.priority.name,
          task.category,
          if (due != null)
            '${words.formatShortMonthDay(due)} '
                '${words.formatTimeOfDay(TimeOfDay.fromDateTime(due))}',
          if (overdue) 'overdue',
          if (task.repeat != TaskRepeat.none) task.repeat.name,
        ].join(', '),
        style: TextStyle(
          fontSize: 12,
          color: overdue ? Colors.redAccent : null,
        ),
      ),
      trailing: IconButton(
        tooltip: 'Delete task',
        icon: const Icon(Icons.delete_outline, size: 18),
        onPressed: () => _delete(task),
      ),
      onTap: () => _edit(task),
    );
  }
}
