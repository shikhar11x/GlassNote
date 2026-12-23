import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../models/note_model.dart';
import 'note_toolbar.dart';
import 'paper.dart';

class StickyNoteCard extends StatefulWidget {
  const StickyNoteCard({
    super.key,
    required this.note,
    required this.onTitleChanged,
    required this.onContentChanged,
    required this.onMove,
    required this.onResize,
    required this.onTogglePin,
    required this.onToggleCollapsed,
    required this.onDuplicate,
    required this.onColorSelected,
    required this.onDelete,
  });

  final NoteModel note;
  final ValueChanged<String> onTitleChanged;
  final ValueChanged<String> onContentChanged;
  final ValueChanged<Offset> onMove;
  final ValueChanged<Offset> onResize;
  final VoidCallback onTogglePin;
  final VoidCallback onToggleCollapsed;
  final VoidCallback onDuplicate;
  final ValueChanged<int> onColorSelected;
  final VoidCallback onDelete;

  @override
  State<StickyNoteCard> createState() => _StickyNoteCardState();
}

class _StickyNoteCardState extends State<StickyNoteCard> {
  bool _hovered = false;
  static final _paperTheme = AppTheme.of(false)
      .copyWith(inputDecorationTheme: const InputDecorationThemeData());
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final note = widget.note;
    final edited = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(note.updatedAt));
    const hand = TextStyle(
      fontFamily: 'Segoe Print',
      fontFamilyFallback: ['Segoe UI'],
      color: ink,
    );

    return Theme(
      data: _paperTheme,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3),
            boxShadow: [
              BoxShadow(
                color: const Color(0x66000000),
                blurRadius: _hovered ? 18 : 9,
                offset: Offset(2, _hovered ? 10 : 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: CustomPaint(
              painter: PaperPainter(paperColor(note.colorValue)),
              child: Material(
                type: MaterialType.transparency,
                child: Column(
                  children: [
                    NoteToolbar(
                      note: note,
                      onMove: widget.onMove,
                      onTogglePin: widget.onTogglePin,
                      onToggleCollapsed: widget.onToggleCollapsed,
                      onDuplicate: widget.onDuplicate,
                      onColorSelected: widget.onColorSelected,
                      onDelete: widget.onDelete,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: TextFormField(
                        initialValue: note.title,
                        onChanged: widget.onTitleChanged,
                        style: hand.copyWith(
                          fontSize: 14,
                          height: 1.4,
                          fontWeight: FontWeight.bold,
                        ),
                        decoration: const InputDecoration.collapsed(
                          hintText: 'Title',
                        ),
                      ),
                    ),
                    if (!note.collapsed)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
                          child: CustomPaint(
                            painter: RuledPainter(_scroll, 13 * 1.7),
                            child: TextFormField(
                              initialValue: note.content,
                              onChanged: widget.onContentChanged,
                              scrollController: _scroll,
                              expands: true,
                              maxLines: null,
                              textAlignVertical: TextAlignVertical.top,
                              style: hand.copyWith(fontSize: 13, height: 1.7),
                              strutStyle: const StrutStyle(
                                fontSize: 13,
                                height: 1.7,
                                forceStrutHeight: true,
                              ),
                              decoration: const InputDecoration.collapsed(
                                hintText: 'Write a note',
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (!note.collapsed) _buildFooter(edited),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(String edited) {
    return Row(
      children: [
        const SizedBox(width: 24),
        Expanded(
          child: Text(
            'Edited $edited',
            style: const TextStyle(fontSize: 11, color: ink),
          ),
        ),
        MouseRegion(
          cursor: SystemMouseCursors.resizeDownRight,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanUpdate: (details) => widget.onResize(details.delta),
            child: const Padding(
              padding: EdgeInsets.all(6),
              child: Icon(Icons.south_east, size: 13, color: ink),
            ),
          ),
        ),
      ],
    );
  }
}
