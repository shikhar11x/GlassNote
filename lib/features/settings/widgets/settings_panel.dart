import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../notes/widgets/paper.dart';
import '../models/app_settings.dart';
import 'system_section.dart';

class SettingsPanel extends StatelessWidget {
  const SettingsPanel({super.key, required this.settings});

  final ValueNotifier<AppSettings> settings;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: settings,
      builder: (context, value, _) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Dark theme'),
            value: value.dark,
            onChanged: (v) => settings.value = value.copyWith(dark: v),
          ),
          SwitchListTile(
            title: const Text('Always on top'),
            value: value.alwaysOnTop,
            onChanged: (v) => settings.value = value.copyWith(alwaysOnTop: v),
          ),
          const SizedBox(height: 12),
          const Text('New note colour'),
          Wrap(
            children: [
              for (final entry in AppConstants.noteColors.entries)
                IconButton(
                  tooltip: entry.key,
                  color: paperColor(entry.value),
                  icon: Icon(
                    value.noteColor == entry.value
                        ? Icons.check_circle
                        : Icons.circle,
                  ),
                  onPressed: () =>
                      settings.value = value.copyWith(noteColor: entry.value),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Text('New note size'),
          SegmentedButton<double>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 200, label: Text('Small')),
              ButtonSegment(value: 220, label: Text('Medium')),
              ButtonSegment(value: 280, label: Text('Large')),
            ],
            selected: {value.noteWidth},
            onSelectionChanged: (v) =>
                settings.value = value.copyWith(noteWidth: v.first),
          ),
          const SizedBox(height: 12),
          const Text('Auto-save delay'),
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 500, label: Text('0.5 s')),
              ButtonSegment(value: 2000, label: Text('2 s')),
              ButtonSegment(value: 5000, label: Text('5 s')),
            ],
            selected: {value.saveDelayMs},
            onSelectionChanged: (v) =>
                settings.value = value.copyWith(saveDelayMs: v.first),
          ),
          const SystemSection(),
          const SizedBox(height: 20),
          OutlinedButton(
            onPressed: () => settings.value = const AppSettings(),
            child: const Text('Reset settings'),
          ),
        ],
      ),
    );
  }
}
