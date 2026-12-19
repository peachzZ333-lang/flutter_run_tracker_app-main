/// โมเดลข้อมูลการวิ่ง 1 รายการ
/// ชื่อคีย์ใน toJson/fromJson ตรงกับคอลัมน์จริงในตาราง run_tb บน Supabase
class Run {
  /// ชื่อคอลัมน์ใน run_tb (สะกดตามที่สร้างไว้ใน Supabase)
  static const String colId = 'id';
  static const String colCreatedAt = 'created_at';
  static const String colWhere = 'runWhere';
  static const String colPerson = 'runPerson';
  static const String colDistance = 'runDistance';
  static const String colImageUrl = 'runImgeUrl';

  /// id ใน Supabase เป็น uuid จึงเก็บเป็น String
  final String? id;
  final DateTime? createdAt;
  final String runWhere;
  final String runPerson;
  final double runDistance;
  final String? runImageUrl;

  const Run({
    this.id,
    this.createdAt,
    required this.runWhere,
    required this.runPerson,
    required this.runDistance,
    this.runImageUrl,
  });

  factory Run.fromJson(Map<String, dynamic> json) {
    return Run(
      id: json[colId]?.toString(),
      createdAt: json[colCreatedAt] != null
          ? DateTime.parse(json[colCreatedAt] as String)
          : null,
      runWhere: json[colWhere] as String? ?? '',
      runPerson: json[colPerson] as String? ?? '',
      runDistance: (json[colDistance] as num?)?.toDouble() ?? 0,
      runImageUrl: json[colImageUrl] as String?,
    );
  }

  /// ใช้ตอน insert/update (ไม่ส่ง id และ created_at ให้ Database สร้างเอง)
  Map<String, dynamic> toJson() {
    return {
      colWhere: runWhere,
      colPerson: runPerson,
      // ระยะทางที่เป็นจำนวนเต็มส่งเป็น int (คอลัมน์ runDistance เป็น int4)
      colDistance: runDistance == runDistance.roundToDouble()
          ? runDistance.toInt()
          : runDistance,
      colImageUrl: runImageUrl,
    };
  }

  Run copyWith({
    String? id,
    DateTime? createdAt,
    String? runWhere,
    String? runPerson,
    double? runDistance,
    String? runImageUrl,
  }) {
    return Run(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      runWhere: runWhere ?? this.runWhere,
      runPerson: runPerson ?? this.runPerson,
      runDistance: runDistance ?? this.runDistance,
      runImageUrl: runImageUrl ?? this.runImageUrl,
    );
  }
}
