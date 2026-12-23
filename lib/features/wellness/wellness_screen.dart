import 'package:material_ui/material_ui.dart';

import '../home/home_screen.dart' show DashCard;
import 'wellness_controller.dart';

class WellnessScreen extends StatelessWidget {
  const WellnessScreen({super.key, required this.controller});
  final WellnessController controller;

  Future<void> _custom(BuildContext context, String key) async {
    var text = '';
    final minutes = await showDialog<int>(
      context: context,
      builder: (context) {
        void submit() => Navigator.pop(context, int.tryParse(text));
        return AlertDialog(
          title: const Text('Custom interval'),
          content: TextField(
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Minutes (1 to 240)'),
            onChanged: (v) => text = v,
            onSubmitted: (_) => submit(),
          ),
          actions: [FilledButton(onPressed: submit, child: const Text('Save'))],
        );
      },
    );
    if (minutes != null && minutes >= 1 && minutes <= 240) {
      controller.setInterval(key, minutes);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(12),
        children: [
          DashCard(
            width: double.infinity,
            title: 'At the laptop for ${controller.sitting.inMinutes} min',
            child: OutlinedButton(
              onPressed: controller.togglePause,
              child: Text(
                controller.paused ? 'Resume reminders' : 'Pause for 1 hour',
              ),
            ),
          ),
          for (final r in wellnessReminders)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: _card(context, r.key, r.title, r.message, r.presets),
            ),
        ],
      ),
    );
  }

  Widget _card(
    BuildContext context,
    String key,
    String title,
    String message,
    List<int> presets,
  ) {
    final current = controller.interval(key);
    final custom = current != 0 && !presets.contains(current);

    return DashCard(
      width: double.infinity,
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final m in [0, ...presets])
                ChoiceChip(
                  label: Text(m == 0 ? 'Off' : '$m min'),
                  selected: current == m,
                  onSelected: (_) => controller.setInterval(key, m),
                ),
              ChoiceChip(
                label: Text(custom ? '$current min' : 'Custom'),
                selected: custom,
                onSelected: (_) => _custom(context, key),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
