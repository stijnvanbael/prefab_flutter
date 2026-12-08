import 'package:prefab_flutter/prefab_flutter.dart';

/// The plural title is inferred from the title.
@Entity(title: 'Category', path: 'categories')
class Category {
  final int id;
  @Field()
  final String name;
  Category({required this.id, required this.name});
  factory Category.fromJson(Map<String, dynamic> json) => throw 0;
  Map<String, dynamic> toJson() => {};
}

/// An explicit plural title overrides the inferred one.
@Entity(title: 'Person', pluralTitle: 'People', path: 'people')
class Person {
  final int id;
  @Field()
  final String name;
  Person({required this.id, required this.name});
  factory Person.fromJson(Map<String, dynamic> json) => throw 0;
  Map<String, dynamic> toJson() => {};
}

/// Nested two levels deep: the list screen's breadcrumb ends in the plural
/// title, the detail screen's in the singular one.
@Entity(title: 'Task', pluralTitle: 'Tasks', path: 'tasks')
class Task {
  final int id;
  @Parent(Person)
  @Field(on: {})
  final int personId;
  @Field()
  final String title;
  Task({required this.id, required this.personId, required this.title});
  factory Task.fromJson(Map<String, dynamic> json) => throw 0;
  Map<String, dynamic> toJson() => {};
}

@Entity(title: 'Task Note', path: 'notes')
class TaskNote {
  final int id;
  @Parent(Task)
  @Field(on: {})
  final int taskId;
  @Field()
  final String text;
  TaskNote({required this.id, required this.taskId, required this.text});
  factory TaskNote.fromJson(Map<String, dynamic> json) => throw 0;
  Map<String, dynamic> toJson() => {};
}
