import 'package:material_ui/material_ui.dart';

const _titles = {
  -1: ('Settings', 'Make GlassNote yours'),
  0: ('Notes', 'Capture it before it slips'),
  1: ('Clock', 'Right now'),
  2: ('Tasks', 'One thing at a time'),
  3: ('Timer', 'Stopwatch and countdown'),
  4: ('Focus', 'Deep work sessions'),
  5: ('Calendar', 'Exams, deadlines and events'),
  6: ('Home', 'Your day at a glance'),
  7: ('Habits', 'Small steps, every day'),
  8: ('Planner', 'Your study plan'),
  9: ('Flashcards', 'Revise and remember'),
  10: ('Wellness', 'Look after yourself'),
  11: ('Ambience', 'Set the mood'),
  12: ('Screen Time', 'Where your time goes'),
};

class PageFrame extends StatelessWidget {
  const PageFrame({super.key, required this.page, required this.child});
  final int page;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final (title, subtitle) = _titles[page]!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Segoe UI Variable Display',
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            layoutBuilder: (current, previous) =>
                Stack(fit: StackFit.expand, children: [...previous, ?current]),
            child: KeyedSubtree(key: ValueKey(page), child: child),
          ),
        ),
      ],
    );
  }
}
