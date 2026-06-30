class Student {
  final String id;
  final String name;
  final String registrationNumber;
  final String course;

  Student({
    required this.id,
    required this.name,
    required this.registrationNumber,
    required this.course,
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'] as String,
      name: json['name'] as String,
      registrationNumber: json['registrationNumber'] as String,
      course: json['course'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'registrationNumber': registrationNumber,
      'course': course,
    };
  }
}
