import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/page_body.dart';
import '../home/home_screen.dart' show DashCard;
import '../notes/widgets/paper.dart';
import '../settings/models/app_settings.dart';

class ClockScreen extends StatefulWidget {
  const ClockScreen({super.key, required this.settings});

  final ValueNotifier<AppSettings> settings;

  @override
  State<ClockScreen> createState() => _ClockScreenState();
}

class _ClockScreenState extends State<ClockScreen> {
  static const _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  DateTime _now = DateTime.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _tick();
  }

  // Schedules each update at the start of the next second.
  void _tick() {
    _now = DateTime.now();
    _timer = Timer(Duration(milliseconds: 1000 - _now.millisecond), () {
      if (mounted) setState(_tick);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: widget.settings,
      builder: (context, s, _) => PageBody(
        children: [
          SizedBox(
            height: 210,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(child: _clock(s)),
            ),
          ),
          DashCard(
            width: double.infinity,
            title: 'Display',
            child: Column(
              children: [
                SettingRow(
                  'Style',
                  SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: 0, label: Text('Simple')),
                      ButtonSegment(value: 1, label: Text('Neon')),
                      ButtonSegment(value: 2, label: Text('Paper')),
                    ],
                    selected: {s.clockStyle},
                    onSelectionChanged: (v) =>
                        widget.settings.value = s.copyWith(clockStyle: v.first),
                  ),
                ),
                SettingRow(
                  '24-hour time',
                  Switch(
                    value: s.clock24h,
                    onChanged: (v) =>
                        widget.settings.value = s.copyWith(clock24h: v),
                  ),
                ),
                SettingRow(
                  'Show seconds',
                  Switch(
                    value: s.clockSeconds,
                    onChanged: (v) =>
                        widget.settings.value = s.copyWith(clockSeconds: v),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _clock(AppSettings s) {
    String two(int n) => n.toString().padLeft(2, '0');
    final hour = s.clock24h
        ? two(_now.hour)
        : '${_now.hour % 12 == 0 ? 12 : _now.hour % 12}';
    final time = [
      hour,
      two(_now.minute),
      if (s.clockSeconds) two(_now.second),
    ].join(':');
    final suffix = s.clock24h ? '' : (_now.hour < 12 ? ' AM' : ' PM');
    final date =
        '${_days[_now.weekday - 1]}, ${_now.day} '
        '${_months[_now.month - 1]} ${_now.year}';

    final color = switch (s.clockStyle) {
      1 => AppColors.cyan,
      2 => ink,
      _ => Theme.of(context).colorScheme.onSurface,
    };

    final content = Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          FittedBox(
            child: Text(
              '$time$suffix',
              style: TextStyle(
                fontSize: 56,
                color: color,
                fontFamily: s.clockStyle == 2 ? 'Segoe Print' : null,
                fontWeight: s.clockStyle == 0
                    ? FontWeight.w300
                    : FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
                shadows: s.clockStyle == 1
                    ? const [Shadow(color: AppColors.cyan, blurRadius: 18)]
                    : null,
              ),
            ),
          ),
          Text(date, style: TextStyle(fontSize: 14, color: color)),
        ],
      ),
    );

    return SizedBox(
      width: double.infinity,
      child: switch (s.clockStyle) {
        1 => DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFF080B18),
            borderRadius: BorderRadius.circular(16),
          ),
          child: content,
        ),
        2 => CustomPaint(
          painter: const PaperPainter(Color(0xFFFFEF9F)),
          child: content,
        ),
        _ => content,
      },
    );
  }
}
