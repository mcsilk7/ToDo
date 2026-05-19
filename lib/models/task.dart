import 'package:intl/intl.dart';

class Task {
  String id;
  String title;
  DateTime date;
  bool isDone;
  int priority; // 0 = low, 1 = medium, 2 = high

  Task({
    required this.id,
    required this.title,
    required this.date,
    this.isDone = false,
    this.priority = 1,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'date': date.toIso8601String(),
        'isDone': isDone,
        'priority': priority,
      };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'],
        title: json['title'],
        date: DateTime.parse(json['date']),
        isDone: json['isDone'] ?? false,
        priority: json['priority'] ?? 1,
      );

  String get formattedDate => DateFormat('EEEE, d MMMM yyyy').format(date);
}