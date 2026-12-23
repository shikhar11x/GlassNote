import 'dart:math';
import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../models/note_model.dart';

class NotesProvider extends ChangeNotifier {
  static const minSize = Size(180, 140);

  NotesProvider([List<NoteModel> initial = const []]) {
    _notes.addAll(initial);
  }

  final List<NoteModel> _notes = []; // last item is drawn on top

  List<NoteModel> get notes => List.unmodifiable([
    ..._notes.where((note) => !note.pinned),
    ..._notes.where((note) => note.pinned),
  ]);

  /// Where a note appears, kept inside the visible area.
  static Rect fit(NoteModel note, Size bounds) {
    final width = min(note.width, bounds.width);
    final height = min(note.collapsed ? 64.0 : note.height, bounds.height);
    return Rect.fromLTWH(
      note.x.clamp(0.0, max(0.0, bounds.width - width)),
      note.y.clamp(0.0, max(0.0, bounds.height - height)),
      width,
      height,
    );
  }

  void add({
    required int color,
    required double width,
    required double height,
  }) {
    final now = DateTime.now();
    final offset = 12.0 + 24 * (_notes.length % 6);
    _notes.add(
      NoteModel(
        id: now.microsecondsSinceEpoch.toString(),
        createdAt: now,
        updatedAt: now,
        x: offset,
        y: offset,
        colorValue: color,
        width: width,
        height: height,
      ),
    );
    notifyListeners();
  }

  void edit(String id, {String? title, String? content}) {
    _replace(
      id,
      (note) => note.copyWith(
        title: title,
        content: content,
        updatedAt: DateTime.now(),
      ),
    );
  }

  void move(String id, Offset delta, Size bounds) {
    _replace(id, (note) {
      final rect = fit(note, bounds).shift(delta);
      return note.copyWith(
        x: rect.left.clamp(0.0, max(0.0, bounds.width - rect.width)),
        y: rect.top.clamp(0.0, max(0.0, bounds.height - rect.height)),
      );
    });
  }

  void resize(String id, Offset delta, Size bounds) {
    _replace(id, (note) {
      final rect = fit(note, bounds);
      return note.copyWith(
        x: rect.left,
        y: rect.top,
        width: (rect.width + delta.dx).clamp(
          minSize.width,
          max(minSize.width, bounds.width - rect.left),
        ),
        height: (rect.height + delta.dy).clamp(
          minSize.height,
          max(minSize.height, bounds.height - rect.top),
        ),
      );
    });
  }

  void bringToFront(String id) {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index < 0 || index == _notes.length - 1) return;
    _notes.add(_notes.removeAt(index));
    notifyListeners();
  }

  void togglePin(String id) =>
      _replace(id, (note) => note.copyWith(pinned: !note.pinned));

  void toggleCollapsed(String id) =>
      _replace(id, (note) => note.copyWith(collapsed: !note.collapsed));

  void setColor(String id, int color) => _replace(
    id,
    (note) => note.copyWith(colorValue: color, updatedAt: DateTime.now()),
  );

  void duplicate(String id) {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index < 0) return;
    final source = _notes[index];
    final now = DateTime.now();
    _notes.add(
      NoteModel(
        id: now.microsecondsSinceEpoch.toString(),
        createdAt: now,
        updatedAt: now,
        title: source.title,
        content: source.content,
        colorValue: source.colorValue,
        x: source.x + 24,
        y: source.y + 24,
        width: source.width,
        height: source.height,
      ),
    );
    notifyListeners();
  }

  NoteModel? delete(String id) {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index < 0) return null;
    final removed = _notes.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restore(NoteModel note) {
    _notes.add(note);
    notifyListeners();
  }

  void _replace(String id, NoteModel Function(NoteModel) change) {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index < 0) return;
    _notes[index] = change(_notes[index]);
    notifyListeners();
  }
}
