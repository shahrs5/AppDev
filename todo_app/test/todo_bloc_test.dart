import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/database_helper.dart';
import 'package:todo_app/todo.dart';
import 'package:todo_app/todo_bloc.dart';
import 'package:todo_app/todo_event.dart';

/// An in-memory stand-in for the database that hands out ids like
/// AUTOINCREMENT does, so the test can check the Stage 3 fix: the id on
/// screen is the id in the table.
class FakeDb extends DatabaseHelper {
  final rows = <int, Todo>{};
  int _next = 1;

  @override
  Future<int> insertTodo(String title) async {
    final id = _next++;
    rows[id] = Todo(id: id, title: title);
    return id;
  }

  @override
  Future<List<Todo>> getTodos() async => rows.values.toList();

  @override
  Future<void> updateIsDone(int id, bool isDone) async {
    final t = rows[id];
    if (t != null) rows[id] = t.copyWith(isDone: isDone);
  }

  @override
  Future<void> deleteTodo(int id) async => rows.remove(id);
}

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  test('ids match the database, so toggle and delete are saved', () async {
    final db = FakeDb();
    final bloc = TodoBloc(db);

    bloc.add(AddTodo('Buy milk'));
    bloc.add(AddTodo('Submit IBF project'));
    await settle();
    expect(bloc.state.todos.map((t) => t.id), db.rows.keys);

    final first = bloc.state.todos.first;
    bloc.add(ToggleTodo(first.id));
    await settle();
    expect(db.rows[first.id]!.isDone, isTrue);

    bloc.add(DeleteTodo(bloc.state.todos.last.id));
    await settle();
    expect(db.rows.length, 1);

    // A "relaunch": a new Bloc on the same database gets everything back.
    final relaunched = TodoBloc(db)..add(LoadTodos());
    await settle();
    expect(relaunched.state.todos.single.isDone, isTrue);

    await bloc.close();
    await relaunched.close();
  });
}
