import 'package:material_ui/material_ui.dart';

const _sections = [
  (
    name: 'Dashboard',
    icon: Icons.grid_view_rounded,
    tabs: [(6, 'Overview'), (1, 'Clock')],
  ),
  (name: 'Notes', icon: Icons.sticky_note_2_outlined, tabs: [(0, 'Notes')]),
  (
    name: 'Tasks',
    icon: Icons.checklist_rounded,
    tabs: [(2, 'Tasks'), (5, 'Calendar')],
  ),
  (
    name: 'Study',
    icon: Icons.menu_book_outlined,
    tabs: [
      (8, 'Planner'),
      (9, 'Flashcards'),
      (4, 'Focus'),
      (3, 'Timer'),
      (11, 'Ambience'),
    ],
  ),
  (
    name: 'Wellbeing',
    icon: Icons.favorite_outline,
    tabs: [(7, 'Habits'), (10, 'Wellness'), (12, 'Screen Time')],
  ),
];

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.page,
    required this.onOpen,
    required this.child,
  });

  final int page; // -1 = settings
  final ValueChanged<int> onOpen;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final matches = _sections.where((s) => s.tabs.any((t) => t.$1 == page));
    final section = matches.isEmpty ? null : matches.first;

    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 760;

        Widget item(IconData icon, String label, bool active, int target) =>
            Tooltip(
              message: label,
              child: InkWell(
                onTap: () => onOpen(target),
                child: SizedBox(
                  height: 44,
                  child: Row(
                    children: [
                      Container(
                        width: 3,
                        height: 24,
                        color: active ? cs.primary : Colors.transparent,
                      ),
                      SizedBox(width: wide ? 16 : 14),
                      Icon(
                        icon,
                        size: 20,
                        color: active ? cs.onSurface : cs.onSurfaceVariant,
                      ),
                      if (wide) ...[
                        const SizedBox(width: 14),
                        Text(
                          label,
                          style: TextStyle(
                            color: active ? cs.onSurface : cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );

        return Row(
          children: [
            SizedBox(
              width: wide ? 180 : 56,
              child: Column(
                children: [
                  for (final s in _sections)
                    item(s.icon, s.name, s == section, s.tabs.first.$1),
                  const Spacer(),
                  item(Icons.settings_outlined, 'Settings', page == -1, -1),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.fromLTRB(0, 0, 8, 8),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: cs.surfaceContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                        child: Text(
                          section?.name ?? 'Settings',
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (section != null && section.tabs.length > 1)
                        _tabs(cs, section.tabs),
                      Divider(height: 1, color: cs.outlineVariant),
                      Expanded(
                        child: KeyedSubtree(key: ValueKey(page), child: child),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _tabs(ColorScheme cs, List<(int, String)> tabs) =>
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            for (final (id, label) in tabs)
              InkWell(
                onTap: () => onOpen(id),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        width: 2,
                        color: id == page ? cs.primary : Colors.transparent,
                      ),
                    ),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      color: id == page ? cs.onSurface : cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
}
