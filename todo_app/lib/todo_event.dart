abstract class TodoEvent {}

/// Stage 3: reads the saved todos back from the database on launch.
class LoadTodos extends TodoEvent {}

class AddTodo extends TodoEvent {
  final String title;
  AddTodo(this.title);
}

class ToggleTodo extends TodoEvent {
  final int id;
  ToggleTodo(this.id);
}

class DeleteTodo extends TodoEvent {
  final int id;
  DeleteTodo(this.id);
}
