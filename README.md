# Daymark Todo

A focused, two-screen Todo list mobile app built with Flutter and Dart. Create tasks with optional notes, keep pending and completed work in view, and store your list and theme preference locally on the device.

## Features

- Add tasks and edit their titles or optional descriptions.
- Mark tasks complete or return them to the pending list.
- Delete tasks and restore the most recently deleted task with **Undo**.
- Separate pending and completed sections, counts, and a completion progress bar.
- Light and dark Material 3 themes, with the selected theme saved locally.
- Form validation, responsive spacing, accessible completion controls, and animated task state changes.
- Task data persists between app launches using `shared_preferences`.

## Technologies

- Flutter / Dart
- Material 3
- `ChangeNotifier` for lightweight state management
- `shared_preferences` for device-local persistence
- `flutter_test` and GitHub Actions for automated checks

## Project structure

```text
lib/
  app.dart                       # App shell and named route setup
  main.dart                      # Preference and controller initialization
  controllers/todo_controller.dart
  data/todo_repository.dart      # Persistence abstraction and implementation
  models/todo_task.dart
  screens/task_form_screen.dart  # Add/edit screen
  screens/todo_list_screen.dart # List screen
  theme/app_theme.dart
  widgets/task_tile.dart
test/
  todo_controller_test.dart
  widget_test.dart
.github/workflows/flutter.yml   # Format, analyze, and test on GitHub
```

## Run the app

The app source and checks are in this repository. Generated Android and iOS runner folders are omitted because the Flutter SDK is unavailable in the current environment. In a Flutter-enabled workspace, generate those runners once, then fetch dependencies and launch the app:

```sh
flutter create --platforms=android,ios .
flutter pub get
flutter run
```

Connect an Android or iOS device, or start an emulator/simulator first. GitHub Actions generates the Android/iOS runners in its temporary checkout, builds an Android debug APK, and uploads it as the `daymark-android-debug` workflow artifact. After a successful run, download the artifact from the workflow run's summary page. The current Codex environment does not include Flutter or Dart, so formatting, analysis, tests, and device execution could not be run here. No Flutter SDK was installed on your laptop during this work.

## Required Flutter concepts

1. **Theme setting:** `TodoApp` switches `MaterialApp.themeMode` between the Material 3 light and dark themes. The selection is stored by the repository.
2. **Routing:** `TodoApp` declares the list (`/`) and task form (`/task`) named routes. A task passed as route arguments opens the form in edit mode.
3. **Animation:** task completion styling animates, task cards resize smoothly, and route navigation uses Material page transitions.
4. **State management:** `TodoController` extends `ChangeNotifier`; screens rebuild from its task and theme state.
5. **Navigation:** the list opens the add/edit screen, and Save, Cancel, or the back button returns to the list while keeping controller state intact.

## Tests and checks

The test suite covers controller add/edit/complete/delete/undo/theme behavior and widget flows for adding, editing, completing, deleting, restoring, and switching themes. GitHub Actions runs formatting checks, `flutter analyze`, `flutter test`, and an Android debug build on pushes and pull requests.

Run locally with:

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test --reporter expanded
```

## Screenshots

Screenshots are placeholders until the app is run on a device or emulator.

- Todo list screen: _add screenshot here_
- Add/edit task screen: _add screenshot here_
- Dark theme: _add screenshot here_

## Submission notes

The project files are prepared locally. The Git remote is configured as `origin`, but this Codex session has not been able to verify access to the repository. No commit or push has been made.
