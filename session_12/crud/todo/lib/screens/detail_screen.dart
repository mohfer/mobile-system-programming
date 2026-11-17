import 'package:flutter/material.dart';

import '../helper.dart';
import '../models/todo.dart';
import '../widgets/collection_state.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({required this.todoId, super.key});

  final int todoId;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  Todo? _todoData;
  String? _error;
  late final TextEditingController _titleController = TextEditingController();
  bool _saving = false;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    _loadTodo();
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _loadTodo() async {
    try {
      final todo = await fetchTodo(widget.todoId);
      if (!mounted) return;
      setState(() {
        _todoData = todo;
        _titleController.text = todo.title;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to load todo. Check your connection.';
      });
    }
  }

  Future<void> _save() async {
    final todo = _todoData;
    if (todo == null) return;

    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Title cannot be empty')),
      );
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      final updated = await updateTodo(todo.copyWith(title: title));
      if (!mounted) return;
      setState(() {
        _todoData = updated;
        _saving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Todo updated')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to update todo')),
      );
    }
  }

  Future<void> _confirmDelete() async {
    final todo = _todoData;
    if (todo == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete todo?'),
        content: Text('"${todo.title}" will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _deleting = true;
    });

    try {
      await deleteTodo(widget.todoId);
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _deleting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to delete todo')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final todo = _todoData;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Todo Detail'),
        actions: [
          IconButton(
            tooltip: 'Delete',
            onPressed: (_deleting || todo == null) ? null : _confirmDelete,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: _deleting
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? CollectionState(message: _error!, error: true)
              : todo == null
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Text(
                          'TODO · ${todo.id}',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _titleController,
                          enabled: !_saving,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Card(
                          margin: EdgeInsets.zero,
                          child: CheckboxListTile(
                            value: todo.completed,
                            onChanged: _saving
                                ? null
                                : (value) {
                                    setState(() {
                                      _todoData = _todoData!
                                          .copyWith(completed: value);
                                    });
                                  },
                            title: Text(
                              'Completed',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Created at ${todo.createdAt}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: _saving ? null : _save,
                          child: _saving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Text('Save Changes'),
                        ),
                      ],
                    ),
    );
  }
}
