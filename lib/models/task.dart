
class Task {
  final String id;
  String title;
  String description;
  DateTime reminderDate;
  bool isCompleted;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.reminderDate,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'reminderDate': reminderDate.toIso8601String(),
      'isCompleted': isCompleted,
    };
  }

  factory Task.fromMap(Map<dynamic, dynamic> map) {
    return Task(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      reminderDate: DateTime.parse(map['reminderDate'] as String),
      isCompleted: map['isCompleted'] as bool? ?? false,
    );
  }
}
