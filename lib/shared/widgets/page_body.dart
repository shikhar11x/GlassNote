import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Centred page column with even gaps between cards.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => ListView(
      padding: EdgeInsets.symmetric(
        horizontal: max(16, (box.maxWidth - 620) / 2),
        vertical: 16,
      ),
      children: [
        for (final child in children) ...[child, const SizedBox(height: 12)],
      ],
    ),
  );
}

class SettingRow extends StatelessWidget {
  const SettingRow(this.label, this.trailing, {super.key});
  final String label;
  final Widget trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        trailing,
      ],
    ),
  );
}
