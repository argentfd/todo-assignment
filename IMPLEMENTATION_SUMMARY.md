# Implementation summary

Daymark Todo is a two-screen Flutter app. The list screen shows todos with
completion checkboxes, optional due dates, and delete actions. The detail screen
creates or edits a todo's title, optional note, and optional due date.

Todos use the `/`, `/todo/new`, and `/todo/:id` routes. Invalid IDs show
“Todo not found”. A `ChangeNotifier` controller keeps the app state available
while navigating, and `shared_preferences` saves todos and the theme setting
locally. The app also includes light and dark Material 3 themes, animated list
changes, and tests for state, persistence, and the main widget flows.

GitHub Actions runs formatting, analysis, tests, and an Android debug build.
The workflow generates the platform runner files in its temporary checkout.
