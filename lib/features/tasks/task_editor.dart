import 'package:material_ui/material_ui.dart';

import 'task_model.dart';

Future<TaskItem?> editTask(BuildContext context, [TaskItem? task]) =>
    showDialog<TaskItem>(context: context, builder: (_) => _TaskEditor(task));

class _TaskEditor extends StatefulWidget {
  const _TaskEditor(this.task);
  final TaskItem? task;

  @override
  State<_TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends State<_TaskEditor> {
  late final _title = TextEditingController(text: widget.task?.title);
  late var _priority = widget.task?.priority ?? TaskPriority.medium;
  late var _category = widget.task?.category ?? taskCategories.first;
  late var _repeat = widget.task?.repeat ?? TaskRepeat.none;
  late DateTime? _due = widget.task?.due;
  late var _remind = widget.task?.remind ?? false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickDue() async {
    final initial = _due ?? DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (!mounted) return;
    setState(
      () => _due = DateTime(
        date.year,
        date.month,
        date.day,
        time?.hour ?? 9,
        time?.minute ?? 0,
      ),
    );
  }

  void _submit() {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    final old = widget.task;
    final now = DateTime.now();
    // Reminders and repeats need a date, so default to today.
    final due =
        _due ??
        (_remind || _repeat != TaskRepeat.none
            ? now.add(const Duration(hours: 1))
            : null);
    Navigator.pop(
      context,
      TaskItem(
        id: old?.id ?? now.microsecondsSinceEpoch.toString(),
        title: title,
        priority: _priority,
        category: _category,
        repeat: _repeat,
        due: due,
        monthDay: due == old?.due ? old?.monthDay : due?.day,
        remind: _remind,
        reminded: due == old?.due && (old?.reminded ?? false),
        completedAt: old?.completedAt,
        nextId: old?.nextId,
      ),
    );
  }

  Widget _chips<T>(
    List<T> values,
    T selected,
    String Function(T) label,
    ValueChanged<T> onSelected,
  ) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final value in values)
          ChoiceChip(
            label: Text(label(value)),
            selected: value == selected,
            onSelected: (_) => setState(() => onSelected(value)),
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final words = MaterialLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(widget.task == null ? 'New task' : 'Edit task'),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _title,
            autofocus: true,
            onSubmitted: (_) => _submit(),
            decoration: const InputDecoration(labelText: 'Task'),
          ),
          _chips(
            TaskPriority.values,
            _priority,
            (p) => p.name,
            (p) => _priority = p,
          ),
          _chips(taskCategories, _category, (c) => c, (c) => _category = c),
          _chips(
            TaskRepeat.values,
            _repeat,
            (r) => r == TaskRepeat.none ? 'no repeat' : r.name,
            (r) => _repeat = r,
          ),
          TextButton.icon(
            icon: const Icon(Icons.event, size: 18),
            onPressed: _pickDue,
            label: Text(
              _due == null
                  ? 'Set due date'
                  : '${words.formatMediumDate(_due!)}, '
                        '${words.formatTimeOfDay(TimeOfDay.fromDateTime(_due!))}',
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Remind me'),
            value: _remind,
            onChanged: (v) => setState(() => _remind = v),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Save task')),
      ],
    );
  }
}
