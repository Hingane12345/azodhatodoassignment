import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'todo.g.dart';

@HiveType(typeId: 1)
class Todo extends HiveObject with EquatableMixin {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final int userId;
  @HiveField(2)
  final String title;
  @HiveField(3)
  final bool completed;
  @HiveField(4)
  final bool pending;

   Todo({
    required this.id,
    required this.userId,
    required this.title,
    required this.completed,
    this.pending = false,
  });

  Todo copyWith({String? id, int? userId, String? title, bool? completed, bool? pending}) {
    return Todo(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      completed: completed ?? this.completed,
      pending: pending ?? this.pending,
    );
  }

  factory Todo.fromJson(Map<String, dynamic> json) {
    return Todo(
      id: json['id'].toString(),
      userId: (json['userId'] ?? 1) as int,
      title: json['title'] as String,
      completed: (json['completed'] ?? false) as bool,
      pending: false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'title': title,
        'completed': completed,
      };

  @override
  List<Object?> get props => [id, userId, title, completed, pending];
}
