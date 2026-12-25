import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/page_body.dart';
import '../home/home_screen.dart' show DashCard;
import 'study_controller.dart';

const _week = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

class PlannerScreen extends StatelessWidget {
  const PlannerScreen({super.key, required this.study});
  final StudyController study;

  Future<void> _edit(BuildContext context, [Subject? subject]) async {
    var name = subject?.name ?? '';
    var target = subject?.targetMin ?? 60;
    final days = {
      ...subject?.weekdays ?? {1, 2, 3, 4, 5},
    };

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialog) => AlertDialog(
          scrollable: true,
          title: Text(subject == null ? 'New subject' : 'Edit subject'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: name,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Subject'),
                onChanged: (v) => name = v,
              ),
              const SizedBox(height: 12),
              const Text('Daily target'),
              Wrap(
                spacing: 6,
                children: [
                  for (final m in [30, 60, 90, 120])
                    ChoiceChip(
                      label: Text('$m min'),
                      selected: target == m,
                      onSelected: (_) => setDialog(() => target = m),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              const Text('Study days'),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (var d = 1; d <= 7; d++)
                    FilterChip(
                      label: Text(_week[d - 1]),
                      selected: days.contains(d),
                      onSelected: (on) =>
                          setDialog(() => on ? days.add(d) : days.remove(d)),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (name.trim().isEmpty) return;
                study.update(() {
                  if (subject == null) {
                    study.subjects.add(
                      Subject(
                        DateTime.now().microsecondsSinceEpoch.toString(),
                        name.trim(),
                        target,
                        days,
                      ),
                    );
                  } else {
                    subject.name = name.trim();
                    subject.targetMin = target;
                    subject.weekdays = days;
                  }
                });
                Navigator.pop(context);
              },
              child: const Text('Save subject'),
            ),
          ],
        ),
      ),
    );
  }

  void _delete(BuildContext context, Subject s) {
    final index = study.subjects.indexOf(s);
    study.update(() => study.subjects.removeAt(index));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Subject deleted'),
        persist: false,
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => study.update(
            () =>
                study.subjects.insert(index.clamp(0, study.subjects.length), s),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: study,
      builder: (context, _) {
        if (study.subjects.isEmpty) {
          return PageBody(
            children: [
              DashCard(
                width: double.infinity,
                title: 'Plan your studies',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Add a subject to set daily targets, track '
                      'chapters and see your week.',
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => _edit(context),
                      icon: const Icon(Icons.add),
                      label: const Text('Add subject'),
                    ),
                  ],
                ),
              ),
            ],
          );
        }

        final weekday = DateTime.now().weekday;
        final todays = study.subjects.where(
          (s) => s.weekdays.contains(weekday),
        );
        final target = todays.fold(0, (sum, s) => sum + s.targetMin);
        final studied = todays.fold(
          0,
          (sum, s) => sum + s.today.clamp(0, s.targetMin),
        );
        final pending = study.subjects.fold(
          0,
          (sum, s) => sum + s.assignments.where((a) => !a.done).length,
        );

        return PageBody(
          children: [
            DashCard(
              width: double.infinity,
              title: 'Today',
              child: Column(
                children: [
                  SettingRow('Studied', Text('$studied of $target min')),
                  SettingRow('Pending assignments', Text('$pending')),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: target == 0 ? 0 : studied / target,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ],
              ),
            ),
            DashCard(
              width: double.infinity,
              title: 'Weekly schedule',
              child: Column(
                children: [
                  for (var d = 1; d <= 7; d++) _day(context, d, d == weekday),
                ],
              ),
            ),
            for (final s in study.subjects)
              KeyedSubtree(key: ValueKey(s.id), child: _subject(context, s)),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: () => _edit(context),
                icon: const Icon(Icons.add),
                label: const Text('Add subject'),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _day(BuildContext context, int day, bool isToday) {
    final cs = Theme.of(context).colorScheme;
    final names = study.subjects
        .where((s) => s.weekdays.contains(day))
        .map((s) => s.name);
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isToday ? cs.primary.withValues(alpha: 0.14) : null,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Text(
              _week[day - 1],
              style: TextStyle(color: isToday ? cs.primary : null),
            ),
          ),
          Expanded(
            child: Text(
              names.isEmpty ? 'Rest day' : names.join(', '),
              style: TextStyle(
                color: names.isEmpty ? cs.onSurfaceVariant : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _subject(BuildContext context, Subject s) {
    final done = s.chapters.where((c) => c.done).length;
    return DashCard(
      width: double.infinity,
      title: s.name,
      action: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Edit subject',
            icon: const Icon(Icons.edit_outlined, size: 18),
            onPressed: () => _edit(context, s),
          ),
          IconButton(
            tooltip: 'Delete subject',
            icon: const Icon(Icons.delete_outline, size: 18),
            onPressed: () => _delete(context, s),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text('${s.today} of ${s.targetMin} min today')),
              TextButton(
                onPressed: s.today > 0 ? () => study.logMinutes(s, -15) : null,
                child: const Text('-15'),
              ),
              FilledButton(
                onPressed: () => study.logMinutes(s, 15),
                child: const Text('+15 min'),
              ),
            ],
          ),
          _section(
            context,
            s,
            'Chapters ($done of ${s.chapters.length})',
            s.chapters,
            false,
          ),
          _section(
            context,
            s,
            'Assignments (${s.assignments.where((a) => !a.done).length} pending)',
            s.assignments,
            true,
          ),
        ],
      ),
    );
  }

  Widget _section(
    BuildContext context,
    Subject s,
    String title,
    List<StudyItem> items,
    bool dated,
  ) {
    final words = MaterialLocalizations.of(context);
    return ExpansionTile(
      key: PageStorageKey('${s.id}-$dated'),
      title: Text(title),
      children: [
        for (final item in items)
          CheckboxListTile(
            dense: true,
            controlAffinity: ListTileControlAffinity.leading,
            value: item.done,
            title: Text(item.name),
            subtitle: item.due == null
                ? null
                : Text('Due ${words.formatShortMonthDay(item.due!)}'),
            onChanged: (v) => study.update(() => item.done = v!),
            secondary: IconButton(
              tooltip: 'Remove',
              icon: const Icon(Icons.close, size: 16),
              onPressed: () => study.update(() => items.remove(item)),
            ),
          ),
        _AddField(
          hint: dated ? 'New assignment' : 'New chapter',
          dated: dated,
          onAdd: (name, due) =>
              study.update(() => items.add(StudyItem(name, due: due))),
        ),
      ],
    );
  }
}

class _AddField extends StatefulWidget {
  const _AddField({
    required this.hint,
    required this.dated,
    required this.onAdd,
  });

  final String hint;
  final bool dated;
  final void Function(String name, DateTime? due) onAdd;

  @override
  State<_AddField> createState() => _AddFieldState();
}

class _AddFieldState extends State<_AddField> {
  final _input = TextEditingController();
  DateTime? _due;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _submit() {
    if (_input.text.trim().isEmpty) return;
    widget.onAdd(_input.text.trim(), _due);
    _input.clear();
    setState(() => _due = null);
  }

  Future<void> _pick() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _due ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date != null && mounted) setState(() => _due = date);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _input,
            decoration: InputDecoration(hintText: widget.hint),
            onSubmitted: (_) => _submit(),
          ),
        ),
        if (widget.dated)
          IconButton(
            tooltip: 'Due date',
            icon: Icon(_due == null ? Icons.event : Icons.event_available),
            onPressed: _pick,
          ),
        IconButton(
          tooltip: 'Add',
          icon: const Icon(Icons.add),
          onPressed: _submit,
        ),
      ],
    );
  }
}
