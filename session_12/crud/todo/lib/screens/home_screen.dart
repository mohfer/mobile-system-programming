import 'package:flutter/material.dart';

import '../helper.dart';
import '../models/todo.dart';
import '../widgets/collection_state.dart';
import '../widgets/todo_card.dart';
import 'create_screen.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Todo>> _todos = fetchTodos();

  void _reload() {
    setState(() {
      _todos = fetchTodos();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Todo App')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const CreateScreen()),
          );
          _reload();
        },
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Todo>>(
        future: _todos,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const CollectionState(
              message: 'Todos could not be loaded. Check your connection.',
              error: true,
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final todos = snapshot.data!;
          if (todos.isEmpty) {
            return const CollectionState(message: 'No todos yet.');
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 88),
            itemCount: todos.length,
            itemBuilder: (context, index) {
              final todo = todos[index];
              return TodoCard(
                title: todo.title,
                createdAt: todo.createdAt,
                completed: todo.completed,
                onTap: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => DetailScreen(todoId: todo.id),
                    ),
                  );
                  _reload();
                },
              );
            },
          );
        },
      ),
    );
  }
}
