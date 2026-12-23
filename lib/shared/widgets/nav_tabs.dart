import 'package:material_ui/material_ui.dart';

class NavTabs extends StatelessWidget {
  const NavTabs({
    super.key,
    required this.index,
    required this.wide,
    required this.onChanged,
  });
  final int index;
  final bool wide;
  final ValueChanged<int> onChanged;

  static const _groups = {
    'OVERVIEW': [
      (6, Icons.home_rounded, 'Home'),
      (0, Icons.sticky_note_2_rounded, 'Notes'),
      (2, Icons.task_alt_rounded, 'Tasks'),
      (5, Icons.calendar_month_rounded, 'Calendar'),
    ],
    'STUDY': [
      (8, Icons.menu_book_rounded, 'Planner'),
      (9, Icons.style_rounded, 'Cards'),
      (4, Icons.self_improvement_rounded, 'Focus'),
      (3, Icons.timer_rounded, 'Timer'),
      (11, Icons.headphones_rounded, 'Ambience'),
    ],
    'LIFE': [
      (7, Icons.local_fire_department_rounded, 'Habits'),
      (10, Icons.favorite_rounded, 'Wellness'),
      (12, Icons.bar_chart_rounded, 'Screen Time'),
      (1, Icons.schedule_rounded, 'Clock'),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: wide ? 168 : 58,
      margin: const EdgeInsets.fromLTRB(8, 0, 0, 8),
      decoration: BoxDecoration(
        color: cs.onSurface.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: ListView(
          padding: const EdgeInsets.all(7),
          children: [
            for (final group in _groups.entries) ...[
              if (wide)
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 0, 6),
                  child: Text(
                    group.key,
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 1.2,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
              for (final (id, icon, label) in group.value)
                Tooltip(
                  message: label,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(13),
                    onTap: () => onChanged(id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      height: 38,
                      margin: const EdgeInsets.only(bottom: 2),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: id == index
                            ? cs.primary.withValues(alpha: 0.16)
                            : cs.primary.withValues(alpha: 0),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            icon,
                            size: 18,
                            color: id == index
                                ? cs.primary
                                : cs.onSurfaceVariant,
                          ),
                          if (wide) ...[
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                label,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
