class StudyTask {
  const StudyTask({
    required this.id,
    required this.title,
    this.note,
    this.done = false,
    required this.createdAt,
    this.completedAt,
  });

  final String id;
  final String title;
  final String? note;
  final bool done;
  final DateTime createdAt;
  final DateTime? completedAt;

  StudyTask copyWith({String? title, String? note, bool? done, DateTime? completedAt}) => StudyTask(
        id: id,
        title: title ?? this.title,
        note: note ?? this.note,
        done: done ?? this.done,
        createdAt: createdAt,
        completedAt: completedAt ?? this.completedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'note': note,
        'done': done,
        'created_at': createdAt.toIso8601String(),
        'completed_at': completedAt?.toIso8601String(),
      };

  factory StudyTask.fromJson(Map<String, dynamic> json) => StudyTask(
        id: json['id'] as String,
        title: json['title'] as String,
        note: json['note'] as String?,
        done: json['done'] as bool? ?? false,
        createdAt: DateTime.parse(json['created_at'] as String),
        completedAt: json['completed_at'] == null ? null : DateTime.parse(json['completed_at'] as String),
      );
}
