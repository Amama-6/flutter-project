class Patient {
  int? id;
  String name;
  String age;
  String gender;
  String phone;
  String disease;
  String medicine;
  String visitDate;
  String updatedAt;

  Patient({
    this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.phone,
    required this.disease,
    required this.medicine,
    required this.visitDate,
    String? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'gender': gender,
      'phone': phone,
      'disease': disease,
      'medicine': medicine,
      'visitDate': visitDate,
      'updatedAt': updatedAt,
    };
  }

  factory Patient.fromMap(Map<String, dynamic> map) {
    return Patient(
      id: map['id'],
      name: map['name'],
      age: map['age'],
      gender: map['gender'],
      phone: map['phone'],
      disease: map['disease'],
      medicine: map['medicine'],
      visitDate: map['visitDate'],
      updatedAt: map['updatedAt'] ?? DateTime.now().toIso8601String(),
    );
  }
}