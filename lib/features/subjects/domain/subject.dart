/// Mata pelajaran milik pengguna. Disimpan lokal dan (best effort) di cloud.
class Subject {
  const Subject({
    required this.id,
    required this.name,
    required this.color,
    required this.createdAt,
  });

  final String id;
  final String name;
  final int color;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'color': color,
        'created_at': createdAt.toIso8601String(),
      };

  factory Subject.fromJson(Map<String, dynamic> json) => Subject(
        id: json['id'] as String,
        name: json['name'] as String? ?? 'Mata pelajaran',
        color: (json['color'] as num?)?.toInt() ?? subjectPalette.first,
        createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
      );
}

/// Warna chip mapel. ARGB, disimpan sebagai int supaya aman di JSON dan SQL.
const subjectPalette = <int>[
  0xFFB8DB7A, // hijau limau
  0xFF95B1EE, // periwinkle
  0xFFF0A58F, // terracotta lembut
  0xFFF2E3B3, // krem
  0xFFB9C3D6, // mist
  0xFFD8C2E8, // lavender
];
