enum TaskPriority { high, medium, low }

enum TaskRepeat { none, daily, weekly, monthly }

const taskCategories = ['College', 'Personal', 'Projects'];

class TaskItem {
  TaskItem({
    required this.id,
    required this.title,
    this.priority = TaskPriority.medium,
    this.category = 'College',
    this.repeat = TaskRepeat.none,
    this.due,
    this.monthDay,
    this.remind = false,
    this.reminded = false,
    this.completedAt,
    this.nextId,
  });

  final String id, title, category;
  final TaskPriority priority;
  final TaskRepeat repeat;
  final DateTime? due;
  final int? monthDay; // keeps "31st of the month" from drifting
  final bool remind;
  bool reminded;
  DateTime? completedAt;
  String? nextId; // next occurrence of a repeating task

  bool get done => completedAt != null;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'priority': priority.name,
    'category': category,
    'repeat': repeat.name,
    'due': due?.toIso8601String(),
    'monthDay': monthDay,
    'remind': remind,
    'reminded': reminded,
    'completedAt': completedAt?.toIso8601String(),
    'nextId': nextId,
  };

  factory TaskItem.fromJson(Map<String, dynamic> j) => TaskItem(
    id: j['id'] as String,
    title: j['title'] as String,
    priority: TaskPriority.values.byName(j['priority'] as String),
    category: j['category'] as String,
    repeat: TaskRepeat.values.byName(j['repeat'] as String),
    due: DateTime.tryParse(j['due'] as String? ?? ''),
    monthDay: j['monthDay'] as int?,
    remind: j['remind'] as bool,
    reminded: j['reminded'] as bool,
    completedAt: DateTime.tryParse(j['completedAt'] as String? ?? ''),
    nextId: j['nextId'] as String?,
  );
}
