/// Jawaban active recall di akhir sesi. Satu baris = satu hal yang diingat.
class RecallNote {
  const RecallNote({
    required this.id,
    required this.content,
    required this.createdAt,
    this.sessionId,
    this.subjectName,
  });

  final String id;
  final String? sessionId;
  final String? subjectName;
  final String content;
  final DateTime createdAt;

  List<String> get items => content
      .split('\n')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  Map<String, dynamic> toJson() => {
        'id': id,
        'session_id': sessionId,
        'subject_name': subjectName,
        'content': content,
        'created_at': createdAt.toIso8601String(),
      };

  factory RecallNote.fromJson(Map<String, dynamic> json) => RecallNote(
        id: json['id'] as String,
        sessionId: json['session_id'] as String?,
        subjectName: json['subject_name'] as String?,
        content: json['content'] as String? ?? '',
        createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
      );
}
