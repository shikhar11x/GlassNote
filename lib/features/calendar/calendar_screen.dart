import 'package:material_ui/material_ui.dart';

import '../tasks/tasks_provider.dart';
import 'calendar_event.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, required this.events, required this.tasks});

  final ValueNotifier<List<CalendarEvent>> events;
  final TasksProvider tasks;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selected = DateUtils.dateOnly(DateTime.now());
  late DateTime _month = DateTime(_selected.year, _selected.month);

  Future<void> _add() async {
    var title = '';
    var type = EventType.important;
    final date = _selected;
    final event = await showDialog<CalendarEvent>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialog) {
          void submit() {
            if (title.trim().isEmpty) return;
            Navigator.pop(
              context,
              CalendarEvent(
                DateTime.now().microsecondsSinceEpoch.toString(),
                title.trim(),
                type,
                date,
              ),
            );
          }

          return AlertDialog(
            scrollable: true,
            title: const Text('New date'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  autofocus: true,
                  decoration: const InputDecoration(labelText: 'Title'),
                  onChanged: (v) => title = v,
                  onSubmitted: (_) => submit(),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final t in EventType.values)
                      ChoiceChip(
                        label: Text(t.label),
                        selected: type == t,
                        onSelected: (_) => setDialog(() => type = t),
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
              FilledButton(onPressed: submit, child: const Text('Save date')),
            ],
          );
        },
      ),
    );
    if (event != null) {
      widget.events.value = [...widget.events.value, event];
    }
  }

  void _delete(CalendarEvent event) {
    widget.events.value = widget.events.value
        .where((e) => e.id != event.id)
        .toList();
  }

  void _changeMonth(int step) =>
      setState(() => _month = DateTime(_month.year, _month.month + step));

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.events, widget.tasks]),
      builder: (context, _) {
        final words = MaterialLocalizations.of(context);
        final events = [...widget.events.value]
          ..sort((a, b) => a.date.compareTo(b.date));
        final today = DateUtils.dateOnly(DateTime.now());
        final onDay = events
            .where((e) => DateUtils.isSameDay(e.date, _selected))
            .toList();
        final dueTasks = widget.tasks.items
            .where((t) => !t.done && DateUtils.isSameDay(t.due, _selected))
            .toList();
        final upcoming = events
            .where((e) => !e.date.isBefore(today))
            .take(5)
            .toList();

        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Previous month',
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _changeMonth(-1),
                ),
                Expanded(
                  child: Text(
                    words.formatMonthYear(_month),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Next month',
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => _changeMonth(1),
                ),
              ],
            ),
            _grid(events, today),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: Text(words.formatMediumDate(_selected))),
                FilledButton.icon(
                  onPressed: _add,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Add date'),
                ),
              ],
            ),
            for (final e in onDay) _tile(e, e.type.label),
            for (final t in dueTasks)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: ListTile(
                  dense: true,
                  leading: const Icon(Icons.task_alt, size: 18),
                  title: Text(t.title),
                  subtitle: const Text('Task due'),
                ),
              ),
            const SizedBox(height: 16),
            const Text(
              'Upcoming',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            if (upcoming.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('Pick a day and add your first exam or deadline'),
              ),
            for (final e in upcoming)
              _tile(e, '${e.type.label}, ${_until(e.date, today)}'),
          ],
        );
      },
    );
  }

  String _until(DateTime date, DateTime today) {
    final days = DateTime.utc(
      date.year,
      date.month,
      date.day,
    ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
    return switch (days) {
      0 => 'today',
      1 => 'tomorrow',
      _ => 'in $days days',
    };
  }

  Widget _tile(CalendarEvent e, String detail) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: ListTile(
      dense: true,
      leading: Icon(Icons.circle, size: 12, color: e.type.color),
      title: Text(e.title),
      subtitle: Text(detail),
      trailing: IconButton(
        tooltip: 'Delete date',
        icon: const Icon(Icons.delete_outline, size: 18),
        onPressed: () => _delete(e),
      ),
    ),
  );

  Widget _grid(List<CalendarEvent> events, DateTime today) {
    final cs = Theme.of(context).colorScheme;
    final blanks = _month.weekday - 1; // week starts on Monday
    final count = DateUtils.getDaysInMonth(_month.year, _month.month);

    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.1,
      children: [
        for (final name in ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'])
          Center(child: Text(name, style: const TextStyle(fontSize: 11))),
        for (var i = 0; i < blanks; i++) const SizedBox(),
        for (var day = 1; day <= count; day++)
          _cell(DateTime(_month.year, _month.month, day), events, today, cs),
      ],
    );
  }

  Widget _cell(
    DateTime date,
    List<CalendarEvent> events,
    DateTime today,
    ColorScheme cs,
  ) {
    final colors = {
      for (final e in events)
        if (DateUtils.isSameDay(e.date, date)) e.type.color,
      if (widget.tasks.items.any(
        (t) => !t.done && DateUtils.isSameDay(t.due, date),
      ))
        cs.onSurface,
    };

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => setState(() => _selected = date),
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: DateUtils.isSameDay(date, _selected)
              ? cs.primaryContainer
              : null,
          border: DateUtils.isSameDay(date, today)
              ? Border.all(color: cs.primary)
              : null,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('${date.day}', style: const TextStyle(fontSize: 12)),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final c in colors.take(4))
                  Icon(Icons.circle, size: 5, color: c),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
