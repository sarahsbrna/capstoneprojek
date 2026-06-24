class Baby {
  final int id;
  final String name;
  final String? gender;

  Baby({required this.id, required this.name, this.gender});

  factory Baby.fromJson(Map<String, dynamic> json) {
    return Baby(
      id: json['id'],
      name: json['nama'] ?? json['name'] ?? 'Bayi', 
      gender: json['gender'],
    );
  }
}