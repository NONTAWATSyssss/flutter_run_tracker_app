class Run {
  const Run({
    this.id,
    this.createdAt,
    required this.runWhere,
    required this.runPerson,
    required this.runDistance,
    this.runImageUrl = '',
  });

  final String? id;
  final DateTime? createdAt;
  final String runWhere;
  final String runPerson;
  final int runDistance;
  final String runImageUrl;

  factory Run.fromJson(Map<String, dynamic> json) => Run(
        id: json['id']?.toString(),
        createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
        runWhere: json['runWhere'] as String? ?? '',
        runPerson: json['runPerson'] as String? ?? '',
        runDistance: json['runDistance'] as int? ?? 0,
        runImageUrl: json['runImageUrl'] as String? ?? '',
      );

  // Supabase กำหนด id และ created_at เมื่อเพิ่มรายการ
  Map<String, dynamic> toJson() => {
        'runWhere': runWhere,
        'runPerson': runPerson,
        'runDistance': runDistance,
        'runImageUrl': runImageUrl,
      };
}
