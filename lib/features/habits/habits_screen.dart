import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../home/home_screen.dart' show DashCard;
import 'habits_controller.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.controller});
  final HabitsController controller;

  Future<void> _add(BuildContext context) async {
    var name = '';
    var target = '1';
    var every = 0;
    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialog) => AlertDialog(
          scrollable: true,
          title: const Text('New habit'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Habit name'),
                onChanged: (v) => name = v,
              ),
              TextFormField(
                initialValue: target,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Daily target'),
                onChanged: (v) => target = v,
              ),
              const SizedBox(height: 12),
              const Text('Remind me'),
              Wrap(
                spacing: 6,
                children: [
                  for (final h in [0, 1, 2, 3])
                    ChoiceChip(
                      label: Text(h == 0 ? 'Off' : 'Every $h h'),
                      selected: every == h,
                      onSelected: (_) => setDialog(() => every = h),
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
                final goal = int.tryParse(target) ?? 0;
                if (name.trim().isEmpty || goal < 1) return;
                controller.add(name.trim(), goal, every);
                Navigator.pop(context);
              },
              child: const Text('Add habit'),
            ),
          ],
        ),
      ),
    );
  }

  void _remove(BuildContext context, Habit habit) {
    controller.remove(habit);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Habit deleted'),
        persist: false,
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => controller.restore(habit),
        ),
      ),
    );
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
            title: 'Weekly consistency: ${controller.weeklyScore}%',
            child: LinearProgressIndicator(
              value: controller.weeklyScore / 100,
              minHeight: 10,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          for (final h in controller.habits)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: _card(context, h),
            ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => _add(context),
            icon: const Icon(Icons.add),
            label: const Text('Add habit'),
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, Habit h) {
    final now = DateTime.now();
    final amount = h.amount(now);

    return DashCard(
      width: double.infinity,
      title: h.name,
      action: IconButton(
        tooltip: 'Delete habit',
        icon: const Icon(Icons.delete_outline, size: 18),
        onPressed: () => _remove(context, h),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '$amount of ${h.target} today, '
                  '${h.streak} day streak',
                ),
              ),
              IconButton.outlined(
                tooltip: 'Less',
                icon: const Icon(Icons.remove, size: 16),
                onPressed: amount > 0
                    ? () => controller.change(h, -h.step)
                    : null,
              ),
              const SizedBox(width: 6),
              IconButton.filled(
                tooltip: 'Add progress',
                icon: const Icon(Icons.add, size: 16),
                onPressed: () => controller.change(h, h.step),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 6; i >= 0; i--)
                _dot(h, DateTime(now.year, now.month, now.day - i)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dot(Habit h, DateTime day) {
    final done = h.doneOn(day);
    return Tooltip(
      message: '${day.day}/${day.month}: ${h.amount(day)} of ${h.target}',
      child: CircleAvatar(
        radius: 13,
        backgroundColor: done
            ? AppColors.green
            : Colors.grey.withValues(alpha: 0.2),
        child: Text(
          '${day.day}',
          style: TextStyle(fontSize: 11, color: done ? Colors.black : null),
        ),
      ),
    );
  }
}
