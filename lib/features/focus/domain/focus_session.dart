/// Satu blok fokus yang tercatat.
class FocusSession {
  const FocusSession({
    required this.id,
    required this.method,
    required this.focusSeconds,
    required this.breakSeconds,
    required this.startedAt,
    required this.endedAt,
    this.taskId,
    this.taskTitle,
    this.subjectId,
    this.subjectName,
    this.completed = true,
    this.interrupted = false,
  });

  final String id;
  final String method;
  final int focusSeconds;
  final int breakSeconds;
  final DateTime startedAt;
  final DateTime endedAt;
  final String? taskId;
  final String? taskTitle;
  final String? subjectId;
  final String? subjectName;
  final bool completed;

  /// Sesi dipotong sistem, misalnya izin aksesibilitas dicabut di tengah sesi.
  final bool interrupted;

  Duration get focus => Duration(seconds: focusSeconds);

  Map<String, dynamic> toJson() => {
        'id': id,
        'method': method,
        'focus_seconds': focusSeconds,
        'break_seconds': breakSeconds,
        'started_at': startedAt.toIso8601String(),
        'ended_at': endedAt.toIso8601String(),
        'task_id': taskId,
        'task_title': taskTitle,
        'subject_id': subjectId,
        'subject_name': subjectName,
        'completed': completed,
        'interrupted': interrupted,
      };

  factory FocusSession.fromJson(Map<String, dynamic> json) => FocusSession(
        id: json['id'] as String,
        method: json['method'] as String? ?? 'pomodoro',
        focusSeconds: (json['focus_seconds'] as num?)?.toInt() ?? 0,
        breakSeconds: (json['break_seconds'] as num?)?.toInt() ?? 0,
        startedAt: DateTime.parse(json['started_at'] as String),
        endedAt: DateTime.parse(json['ended_at'] as String),
        taskId: json['task_id'] as String?,
        taskTitle: json['task_title'] as String?,
        subjectId: json['subject_id'] as String?,
        subjectName: json['subject_name'] as String?,
        completed: json['completed'] as bool? ?? true,
        interrupted: json['interrupted'] as bool? ?? false,
      );
}
