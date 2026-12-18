# Daymark Todo

A simple two-screen Flutter app for creating, editing, and tracking todos.

## Features

- Add, edit, complete, and delete todos.
- Save an optional note and due date with each todo.
- Keep todos and the light/dark theme preference on the device.
- Use animated list updates and a responsive Material 3 interface.

## Technologies

- Flutter and Dart
- `material_ui` for Material Design widgets and theming
- `ChangeNotifier` for app state
- `shared_preferences` for local storage
- `flutter_test` for automated tests

## Run the app

Install the Flutter SDK, connect an Android device or start an emulator, then run:

```sh
flutter create --platforms=android,ios .
flutter pub get
flutter run
```

Run the checks and build an Android debug APK with:

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug
```

## AI usage

AI assisted with planning, code suggestions, and debugging. The student reviewed
the implementation and is responsible for understanding and explaining it.
AI-generated code is not represented as independently written.
