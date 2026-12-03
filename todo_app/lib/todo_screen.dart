import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'todo_bloc.dart';
import 'todo_event.dart';
import 'todo_state.dart';

/// Same screen as Stage 1: it only ever talks to TodoBloc, never to the
/// database. (Stateful only so the text controller is kept and disposed.)
class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});
  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _add() {
    final text = controller.text.trim();
    if (text.isEmpty) return;
    context.read<TodoBloc>().add(AddTodo(text));
    controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Todo')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: controller,
                decoration: const InputDecoration(hintText: 'New todo'),
                onSubmitted: (_) => _add(),
              ),
            ),
            IconButton(icon: const Icon(Icons.add), onPressed: _add),
          ]),
        ),
        Expanded(
          child: BlocBuilder<TodoBloc, TodoState>(
            builder: (context, state) => ListView(
              children: state.todos
                  .map((t) => CheckboxListTile(
                        value: t.isDone,
                        title: Text(t.title),
                        onChanged: (_) =>
                            context.read<TodoBloc>().add(ToggleTodo(t.id)),
                        secondary: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () =>
                              context.read<TodoBloc>().add(DeleteTodo(t.id)),
                        ),
                      ))
                  .toList(),
            ),
          ),
        ),
      ]),
    );
  }
}
