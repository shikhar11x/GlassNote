import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/custom_icon_button.dart';
import '../models/note_model.dart';
import 'paper.dart';

class NoteToolbar extends StatelessWidget {
  const NoteToolbar({
    super.key,
    required this.note,
    required this.onMove,
    required this.onTogglePin,
    required this.onToggleCollapsed,
    required this.onDuplicate,
    required this.onColorSelected,
    required this.onDelete,
  });

  final NoteModel note;
  final ValueChanged<Offset> onMove;
  final VoidCallback onTogglePin;
  final VoidCallback onToggleCollapsed;
  final VoidCallback onDuplicate;
  final ValueChanged<int> onColorSelected;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 30,
      child: Row(
        children: [
          Expanded(
            child: MouseRegion(
              cursor: SystemMouseCursors.move,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanUpdate: (details) => onMove(details.delta),
                child: Center(
                  child: Transform.rotate(
                    angle: -0.04,
                    child: Container(
                      width: 64,
                      height: 16,
                      color: Colors.white54,
                    ),
                  ),
                ),
              ),
            ),
          ),
          CustomIconButton(
            icon: note.pinned ? Icons.push_pin : Icons.push_pin_outlined,
            tooltip: note.pinned ? 'Unpin note' : 'Pin note',
            active: note.pinned,
            onPressed: onTogglePin,
          ),
          CustomIconButton(
            icon: note.collapsed ? Icons.expand_more : Icons.expand_less,
            tooltip: note.collapsed ? 'Expand note' : 'Collapse note',
            onPressed: onToggleCollapsed,
          ),
          _buildMenu(),
        ],
      ),
    );
  }

  Widget _buildMenu() {
    return MenuAnchor(
      builder: (context, controller, _) => CustomIconButton(
        icon: Icons.more_horiz,
        tooltip: 'Note menu',
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
      ),
      menuChildren: [
        Builder(
          builder: (context) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final entry in AppConstants.noteColors.entries)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Tooltip(
                      message: entry.key,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          onColorSelected(entry.value);
                          MenuController.maybeOf(context)?.close();
                        },
                        child: CircleAvatar(
                          radius: 10,
                          backgroundColor: paperColor(entry.value),
                          child: note.colorValue == entry.value
                              ? const Icon(Icons.check, size: 12, color: ink)
                              : null,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.copy, size: 16),
          onPressed: onDuplicate,
          child: const Text('Duplicate'),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.delete_outline, size: 16),
          onPressed: onDelete,
          child: const Text('Delete'),
        ),
      ],
    );
  }
}
