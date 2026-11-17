import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models/todo.dart';

const _baseUrl = 'http://192.168.1.180:8080';

Future<List<Todo>> fetchTodos() async {
  final response = await http.get(
    Uri.parse('$_baseUrl/todos'),
    headers: {'Accept': 'application/json'},
  );

  if (response.statusCode != 200) {
    throw Exception('Failed to load todos (${response.statusCode})');
  }

  final todos = jsonDecode(response.body) as List<dynamic>;
  return todos
      .map((todo) => Todo.fromJson(todo as Map<String, dynamic>))
      .toList();
}

Future<Todo> fetchTodo(int id) async {
  final response = await http.get(
    Uri.parse('$_baseUrl/todos/$id'),
    headers: {'Accept': 'application/json'},
  );

  if (response.statusCode != 200) {
    throw Exception('Failed to load todo (${response.statusCode})');
  }

  return Todo.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
}

Future<Todo> createTodo(String title) async {
  final response = await http.post(
    Uri.parse('$_baseUrl/todos'),
    headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
    body: jsonEncode({'title': title}),
  );

  if (response.statusCode != 201) {
    throw Exception('Failed to create todo (${response.statusCode})');
  }

  return Todo.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
}

Future<Todo> updateTodo(Todo todo) async {
  final response = await http.put(
    Uri.parse('$_baseUrl/todos/${todo.id}'),
    headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
    body: jsonEncode({'title': todo.title, 'completed': todo.completed}),
  );

  if (response.statusCode != 200) {
    throw Exception('Failed to update todo (${response.statusCode})');
  }

  return Todo.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
}

Future<void> deleteTodo(int id) async {
  final response = await http.delete(Uri.parse('$_baseUrl/todos/$id'));

  if (response.statusCode != 204) {
    throw Exception('Failed to delete todo (${response.statusCode})');
  }
}
