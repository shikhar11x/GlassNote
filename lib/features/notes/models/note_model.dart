class NoteModel {
  const NoteModel({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.x,
    required this.y,
    this.title = '',
    this.content = '',
    this.colorValue = 0xFF242A42,
    this.width = 220,
    this.height = 190,
    this.pinned = false,
    this.collapsed = false,
  });

  final String id, title, content;
  final int colorValue;
  final DateTime createdAt, updatedAt;
  final double x, y, width, height;
  final bool pinned, collapsed;

  NoteModel copyWith({
    String? title,
    String? content,
    int? colorValue,
    DateTime? updatedAt,
    double? x,
    double? y,
    double? width,
    double? height,
    bool? pinned,
    bool? collapsed,
  }) {
    return NoteModel(
      id: id,
      createdAt: createdAt,
      title: title ?? this.title,
      content: content ?? this.content,
      colorValue: colorValue ?? this.colorValue,
      updatedAt: updatedAt ?? this.updatedAt,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      pinned: pinned ?? this.pinned,
      collapsed: collapsed ?? this.collapsed,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'color': colorValue,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'x': x,
    'y': y,
    'width': width,
    'height': height,
    'pinned': pinned,
    'collapsed': collapsed,
  };

  factory NoteModel.fromJson(Map<String, dynamic> json) => NoteModel(
    id: json['id'] as String,
    title: json['title'] as String,
    content: json['content'] as String,
    colorValue: json['color'] as int,
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    x: (json['x'] as num).toDouble(),
    y: (json['y'] as num).toDouble(),
    width: (json['width'] as num).toDouble(),
    height: (json['height'] as num).toDouble(),
    pinned: json['pinned'] as bool,
    collapsed: json['collapsed'] as bool? ?? false, // older files
  );
}
