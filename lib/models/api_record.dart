class ApiRecord {
  final int id;
  final int userId;
  final String title;
  final String body;

  ApiRecord({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
  });

  factory ApiRecord.fromJson(Map<String, dynamic> json) {
    return ApiRecord(
      id: json['id'] as int,
      userId: json['userId'] as int,
      title: json['title'] as String,
      body: json['body'] as String,
    );
  }

  ApiRecord copyWith({int? id, int? userId, String? title, String? body}) {
    return ApiRecord(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      body: body ?? this.body,
    );
  }
}
