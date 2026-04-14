import 'package:hive_flutter/hive_flutter.dart';
part 'database.g.dart';

@HiveType(typeId: 1)
class TodoModel {
  @HiveField(0)
  String? todo;
  @HiveField(1)
  String? description;
  @HiveField(2)
  bool isDone;

  TodoModel({required this.todo, required this.isDone, this.description = ''});
}

@HiveType(typeId: 2)
class TodoList {
  @HiveField(0)
  List<TodoModel> items;

  TodoList({required this.items});
}