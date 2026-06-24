class CryRecord {
  final String categoryName;
  final String confidence;
  final String createdAt;

  CryRecord({required this.categoryName, required this.confidence, required this.createdAt});

  factory CryRecord.fromJson(Map<String, dynamic> json) {
    return CryRecord(
      categoryName: json['category'] != null ? json['category']['name'] : 'Umum',
      confidence: json['confidence']?.toString() ?? '0',
      createdAt: json['created_at'] ?? '',
    );
  }
}