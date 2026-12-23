import 'package:material_ui/material_ui.dart';

import '../timer/timer_screen.dart' show formatDuration;
import 'pomodoro_controller.dart';

class FocusScreen extends StatelessWidget {
  const FocusScreen({super.key, required this.pomodoro});
  final PomodoroController pomodoro;

  @override
  Widget build(BuildContext context) {
    final p = pomodoro;
    return ListenableBuilder(
      listenable: Listenable.merge([p, p.history]),
      builder: (context, _) {
        final s = p.settings.value;
        final now = DateTime.now();
        final start = DateTime(now.year, now.month, now.day);
        final today = p.history.sessions.where(
          (e) => e.source == 'Focus' && !e.endedAt.isBefore(start),
        );
        final minutes = today.fold(0, (sum, e) => sum + e.seconds) ~/ 60;
        final left = p.remaining;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              children: [
                for (final (phase, label) in const [
                  (Phase.focus, 'Focus'),
                  (Phase.shortBreak, 'Short break'),
                  (Phase.longBreak, 'Long break'),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: p.phase == phase,
                    onSelected: (_) => p.select(phase),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: SizedBox.square(
                dimension: 190,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: (left.inMilliseconds / p.total.inMilliseconds)
                          .clamp(0.0, 1.0),
                      strokeWidth: 10,
                      strokeCap: StrokeCap.round,
                      backgroundColor: Colors.white12,
                    ),
                    Center(
                      child: Text(
                        formatDuration(
                          Duration(
                            seconds: (left.inMilliseconds + 999) ~/ 1000,
                          ),
                        ),
                        style: const TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FilledButton(
                  onPressed: p.toggle,
                  child: Text(p.running ? 'Pause' : 'Start'),
                ),
                const SizedBox(width: 8),
                OutlinedButton(onPressed: p.reset, child: const Text('Reset')),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Today: $minutes of ${s.goalMin} min, '
              '${today.length} sessions',
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: (minutes / s.goalMin).clamp(0.0, 1.0),
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 12),
            _stepper(
              'Focus',
              s.focusMin,
              5,
              5,
              120,
              (v) => p.settings.value = s.copyWith(focusMin: v),
            ),
            _stepper(
              'Short break',
              s.shortMin,
              1,
              1,
              30,
              (v) => p.settings.value = s.copyWith(shortMin: v),
            ),
            _stepper(
              'Long break',
              s.longMin,
              5,
              15,
              30,
              (v) => p.settings.value = s.copyWith(longMin: v),
            ),
            _stepper(
              'Daily goal',
              s.goalMin,
              15,
              15,
              600,
              (v) => p.settings.value = s.copyWith(goalMin: v),
            ),
          ],
        );
      },
    );
  }

  Widget _stepper(
    String label,
    int value,
    int step,
    int min,
    int max,
    ValueChanged<int> onChanged,
  ) => Row(
    children: [
      Expanded(child: Text(label)),
      IconButton(
        tooltip: 'Less',
        icon: const Icon(Icons.remove, size: 16),
        onPressed: value > min ? () => onChanged(value - step) : null,
      ),
      Text('$value min'),
      IconButton(
        tooltip: 'More',
        icon: const Icon(Icons.add, size: 16),
        onPressed: value < max ? () => onChanged(value + step) : null,
      ),
    ],
  );
}
