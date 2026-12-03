# Offline Storage — CSE-450 class activities

This branch holds two Flutter apps.

## 1. Product Explorer (repo root): shared_preferences + sqflite

- `lib/settings_service.dart` wraps shared_preferences. It stores dark mode and the last category chip.
- `lib/database_helper.dart` is the sqflite `cached_products` table, with `cacheProducts`, `getCachedProducts` and `clearCache`.
- `lib/product_bloc.dart` follows "local first, network second". `LoadProducts` shows the cached products straight away, then fetches fresh data, saves it and updates the screen. It shows an error only when it is offline *and* nothing is cached.
- Categories come from the products, so the chips also work offline. Fresh data keeps the current category and search applied.
- `lib/theme_cubit.dart` and the switch in the app bar handle dark mode. `main.dart` reads the saved theme before the first frame.
- `lib/home_screen.dart` reopens on the last category and saves it each time a chip is picked.
- `test/offline_test.dart` covers online, offline with a cache, offline without a cache, and a refresh keeping the filter.

## 2. Todo app (`todo_app/`): BLoC + sqflite

- Stage 1 is `TodoBloc` with add, toggle and delete.
- Stage 2 is `database_helper.dart`, the `todos` table with `AUTOINCREMENT`.
- Stage 3 has the fix. The id comes from `insertTodo()` *before* the `Todo` is built. The buggy version invented a `DateTime.now()` id, so toggles and deletes changed zero rows.
- Stage 4 is `main.dart`: `TodoBloc(DatabaseHelper())..add(LoadTodos())`.
- `test/todo_bloc_test.dart` checks that ids match the database and that a relaunch restores todos, including which ones are checked.

## Run

```
flutter pub get && flutter run            # Product Explorer
cd todo_app && flutter pub get && flutter run
```
