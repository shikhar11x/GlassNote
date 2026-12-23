import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../home/home_screen.dart' show DashCard;
import 'screen_time_controller.dart';

String _time(int seconds) {
  final hours = seconds ~/ 3600, minutes = seconds % 3600 ~/ 60;
  return hours > 0 ? '${hours}h ${minutes}m' : '${minutes}m';
}

const _colors = {
  AppKind.productive: AppColors.green,
  AppKind.neutral: Colors.blueGrey,
  AppKind.distracting: AppColors.orange,
};

class ScreenTimeScreen extends StatefulWidget {
  const ScreenTimeScreen({super.key, required this.controller});
  final ScreenTimeController controller;

  @override
  State<ScreenTimeScreen> createState() => _ScreenTimeScreenState();
}

class _ScreenTimeScreenState extends State<ScreenTimeScreen> {
  bool _weekly = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final now = DateTime.now();
        final days = [
          for (var i = 6; i >= 0; i--)
            DateTime(now.year, now.month, now.day - i),
        ];
        final apps = <String, int>{};
        for (final day in _weekly ? days : [days.last]) {
          c.usage(day).forEach((app, s) => apps[app] = (apps[app] ?? 0) + s);
        }
        final list = apps.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        final total = list.fold(0, (sum, e) => sum + e.value);
        int of(AppKind kind) => list
            .where((e) => c.kind(e.key) == kind)
            .fold(0, (sum, e) => sum + e.value);
        final tracked = days.where((d) => c.total(d) > 0).length;

        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Center(
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: false, label: Text('Today')),
                  ButtonSegment(value: true, label: Text('Last 7 days')),
                ],
                selected: {_weekly},
                onSelectionChanged: (v) => setState(() => _weekly = v.first),
              ),
            ),
            const SizedBox(height: 12),
            DashCard(
              width: double.infinity,
              title: _time(total),
              action: TextButton(
                onPressed: c.togglePause,
                child: Text(c.paused ? 'Resume tracking' : 'Pause tracking'),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (list.isNotEmpty) Text('Most used: ${list.first.key}'),
                  if (_weekly && tracked > 0)
                    Text('Daily average: ${_time(total ~/ tracked)}'),
                  const SizedBox(height: 8),
                  for (final kind in AppKind.values)
                    Text(
                      '${kind.name}: ${_time(of(kind))}',
                      style: TextStyle(color: _colors[kind]),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            DashCard(
              width: double.infinity,
              title: 'Daily usage',
              child: _chart(days),
            ),
            const SizedBox(height: 12),
            DashCard(
              width: double.infinity,
              title: 'Apps',
              child: Column(
                children: [
                  if (list.isEmpty)
                    const Text('Use any app and it will appear here'),
                  for (final e in list.take(15))
                    _row(e.key, e.value, list.first.value),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _chart(List<DateTime> days) {
    final c = widget.controller;
    final top = days.fold(1, (m, d) => max(m, c.total(d)));
    return SizedBox(
      height: 140,
      child: Row(
        children: [
          for (final day in days)
            Expanded(
              child: Tooltip(
                message: _time(c.total(day)),
                child: Column(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          heightFactor: c.total(day) / top,
                          child: Container(
                            width: 20,
                            decoration: BoxDecoration(
                              color: AppColors.green,
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Text('${day.day}', style: const TextStyle(fontSize: 11)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _row(String app, int seconds, int top) {
    final c = widget.controller;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$app, ${_time(seconds)}'),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: seconds / max(top, 1),
                  color: _colors[c.kind(app)],
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(6),
                ),
              ],
            ),
          ),
          PopupMenuButton<AppKind>(
            tooltip: 'Set category',
            icon: Icon(Icons.label_outline, color: _colors[c.kind(app)]),
            onSelected: (kind) => c.setKind(app, kind),
            itemBuilder: (context) => [
              for (final kind in AppKind.values)
                PopupMenuItem(value: kind, child: Text(kind.name)),
            ],
          ),
        ],
      ),
    );
  }
}
