class Baby {
  final int id;
  final String name;
  final String? gender;
  final String? dob;
  final int? userId;

  Baby({required this.id, required this.name, this.gender, required this.dob, required this.userId});

  factory Baby.fromJson(Map<String, dynamic> json) {
    return Baby(
      id: json['id'],
      name: json['nama'] ?? json['name'] ?? 'Bayi', 
      gender: json['gender'],
      dob: json['date_of_birth'],
      userId: json['user_id'],
    );
  }
}