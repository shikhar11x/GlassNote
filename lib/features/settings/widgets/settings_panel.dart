import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/window_service.dart';
import '../../../shared/widgets/page_body.dart';
import '../../home/home_screen.dart' show DashCard;
import '../../notes/widgets/paper.dart';
import '../models/app_settings.dart';
import 'system_section.dart';

class SettingsPanel extends StatelessWidget {
  const SettingsPanel({super.key, required this.settings});
  final ValueNotifier<AppSettings> settings;

  Widget _card(String title, List<Widget> children) => DashCard(
    width: double.infinity,
    title: title,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    ),
  );

  Widget _switch(String label, bool value, ValueChanged<bool> onChanged) =>
      SettingRow(label, Switch(value: value, onChanged: onChanged));

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: settings,
      builder: (context, v, _) => PageBody(
        children: [
          _card('General', [
            _switch(
              'Dark theme',
              v.dark,
              (x) => settings.value = v.copyWith(dark: x),
            ),
            _switch(
              'Keep mini widget on top',
              v.alwaysOnTop,
              (x) => settings.value = v.copyWith(alwaysOnTop: x),
            ),
            const SystemSection(),
          ]),
          _card('New notes', [
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final c in AppConstants.noteColors.entries)
                  Tooltip(
                    message: c.key,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () =>
                          settings.value = v.copyWith(noteColor: c.value),
                      child: CircleAvatar(
                        radius: 15,
                        backgroundColor: paperColor(c.value),
                        child: v.noteColor == c.value
                            ? const Icon(Icons.check, size: 16, color: ink)
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            SettingRow(
              'Size',
              SegmentedButton<double>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 200, label: Text('S')),
                  ButtonSegment(value: 220, label: Text('M')),
                  ButtonSegment(value: 280, label: Text('L')),
                ],
                selected: {v.noteWidth},
                onSelectionChanged: (x) =>
                    settings.value = v.copyWith(noteWidth: x.first),
              ),
            ),
          ]),
          _card('Saving', [
            SettingRow(
              'Auto-save delay',
              SegmentedButton<int>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 500, label: Text('0.5 s')),
                  ButtonSegment(value: 2000, label: Text('2 s')),
                  ButtonSegment(value: 5000, label: Text('5 s')),
                ],
                selected: {v.saveDelayMs},
                onSelectionChanged: (x) =>
                    settings.value = v.copyWith(saveDelayMs: x.first),
              ),
            ),
          ]),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () => settings.value = const AppSettings(),
                child: const Text('Reset settings'),
              ),
              OutlinedButton(
                onPressed: WindowService.exit,
                child: const Text('Exit GlassNote'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
