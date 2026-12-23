import 'package:material_ui/material_ui.dart';

import 'timer_controller.dart';

String formatDuration(Duration d) {
  String two(int n) => n.toString().padLeft(2, '0');
  final hours = d.inHours;
  return '${hours > 0 ? '$hours:' : ''}'
      '${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
}

class TimerScreen extends StatelessWidget {
  const TimerScreen({super.key, required this.timer});

  final TimerController timer;

  Future<void> _custom(BuildContext context) async {
    var text = '';
    final minutes = await showDialog<int>(
      context: context,
      builder: (context) {
        void submit() => Navigator.pop(context, int.tryParse(text));
        return AlertDialog(
          title: const Text('Custom countdown'),
          content: TextField(
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Minutes (1 to 999)'),
            onChanged: (v) => text = v,
            onSubmitted: (_) => submit(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(onPressed: submit, child: const Text('Set time')),
          ],
        );
      },
    );
    if (minutes != null && minutes > 0 && minutes < 1000) {
      timer.setCountdown(Duration(minutes: minutes));
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = MaterialLocalizations.of(context);
    return ListenableBuilder(
      listenable: timer,
      builder: (context, _) {
        final countdown = timer.countdownMode;
        final running = countdown
            ? timer.countdownRunning
            : timer.stopwatchRunning;
        final elapsed = timer.elapsed;
        // Round up so a countdown shows 00:00 only when it has finished.
        final shown = countdown
            ? formatDuration(
                Duration(
                  seconds: (timer.remaining.inMilliseconds + 999) ~/ 1000,
                ),
              )
            : '${formatDuration(elapsed)}.'
                  '${elapsed.inMilliseconds % 1000 ~/ 100}';

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: false, label: Text('Stopwatch')),
                  ButtonSegment(value: true, label: Text('Countdown')),
                ],
                selected: {countdown},
                onSelectionChanged: (v) => timer.setMode(v.first),
              ),
            ),
            const SizedBox(height: 16),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                shown,
                style: const TextStyle(
                  fontSize: 52,
                  fontWeight: FontWeight.w300,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
            if (countdown)
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 6,
                children: [
                  for (final m in [5, 15, 25, 50])
                    ChoiceChip(
                      label: Text('$m min'),
                      selected: timer.countdownTotal.inMinutes == m,
                      onSelected: (_) =>
                          timer.setCountdown(Duration(minutes: m)),
                    ),
                  ActionChip(
                    label: const Text('Custom'),
                    onPressed: () => _custom(context),
                  ),
                ],
              ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  onPressed: countdown
                      ? timer.toggleCountdown
                      : timer.toggleStopwatch,
                  child: Text(running ? 'Pause' : 'Start'),
                ),
                if (!countdown)
                  OutlinedButton(
                    onPressed: running ? timer.lap : null,
                    child: const Text('Lap'),
                  ),
                OutlinedButton(
                  onPressed: countdown
                      ? timer.resetCountdown
                      : timer.resetStopwatch,
                  child: const Text('Reset'),
                ),
                if (!countdown)
                  OutlinedButton(
                    onPressed: elapsed.inSeconds > 0
                        ? timer.saveStopwatch
                        : null,
                    child: const Text('Save session'),
                  ),
              ],
            ),
            if (!countdown)
              for (var i = 0; i < timer.laps.length; i++)
                ListTile(
                  dense: true,
                  title: Text('Lap ${timer.laps.length - i}'),
                  trailing: Text(formatDuration(timer.laps[i])),
                ),
            const Divider(height: 32),
            Text('Studied today: ${formatDuration(timer.today)}'),
            for (final s in timer.sessions.take(10))
              ListTile(
                dense: true,
                title: Text(
                  '${formatDuration(Duration(seconds: s.seconds))}, '
                  '${s.source}',
                ),
                subtitle: Text(
                  '${words.formatShortMonthDay(s.endedAt)}, '
                  '${words.formatTimeOfDay(TimeOfDay.fromDateTime(s.endedAt))}',
                ),
                trailing: IconButton(
                  tooltip: 'Delete session',
                  icon: const Icon(Icons.delete_outline, size: 18),
                  onPressed: () => timer.removeSession(s),
                ),
              ),
          ],
        );
      },
    );
  }
}
