import 'package:material_ui/material_ui.dart';

enum EventType {
  important('Important', Color(0xFFFACC15)),
  assignment('Assignment', Color(0xFF38BDF8)),
  exam('Exam', Color(0xFFFB7185)),
  event('Event', Color(0xFFA78BFA));

  const EventType(this.label, this.color);
  final String label;
  final Color color;
}

class CalendarEvent {
  const CalendarEvent(this.id, this.title, this.type, this.date);

  final String id, title;
  final EventType type;
  final DateTime date;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'type': type.name,
    'date': date.toIso8601String(),
  };

  factory CalendarEvent.fromJson(Map<String, dynamic> j) => CalendarEvent(
    j['id'] as String,
    j['title'] as String,
    EventType.values.byName(j['type'] as String),
    DateTime.parse(j['date'] as String),
  );
}
