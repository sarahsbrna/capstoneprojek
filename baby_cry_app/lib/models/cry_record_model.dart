class CryRecord {
  final int id;
  final int? babyId;
  final int? userId;
  final String? categoryName; // Boleh null [4]
  final String? confidence;   // Boleh null [4]
  final String? createdAt;    // Boleh null [4]
  final String? babyName;     // Boleh null [4]
  final String? parentName;   // Boleh null [4]

  CryRecord({
    required this.id,
    this.babyId,
    this.userId,
    this.categoryName,
    this.confidence,
    this.createdAt,
    this.babyName,
    this.parentName,
  });

  factory CryRecord.fromJson(Map<String, dynamic> json) {
    return CryRecord(
      id: json['id'] ?? 0,
      babyId: json['baby_id'],
      userId: json['user_id'],
      categoryName: json['category_name'] ?? json['categoryName'],
      confidence: json['confidence']?.toString(), // Konversi aman jika berupa angka dari DB
      createdAt: json['created_at'] ?? json['createdAt'],
      babyName: json['baby_name'] ?? json['babyName'],
      parentName: json['parent_name'] ?? json['parentName'],
    );
  }
}