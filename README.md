# TaskMate – Smart To-Do List App

A clean, Material 3 **Flutter / Dart** task manager with **natural-language quick-add parsing**, **smart urgency scoring**, **expandable subtasks**, **swipe gestures with Undo**, **dark mode**, and a **Smart Insights** analytics dashboard.

## Features

- **Natural-Language Quick Add**: Type tasks naturally and watch tags auto-detect in real time:
  - `Submit AI report tomorrow !urgent #study 45m`
  - `Prepare demo slides p2 in 3 days #work 2h`
  - `Morning run monday 30m #health`
- **Smart Urgency Scoring (`Smart Score`)**: Ranks pending tasks by priority weight, overdue penalty, due-date proximity, subtask momentum, and quick-win duration (`<= 20m`).
- **Smart Focus Banner**: Highlights the single highest-impact task to tackle next.
- **Full Task Management**: Create, edit, search, filter (`All`, `Today`, `Upcoming`, `Done`), filter by category, sort (`Smart Score`, `Due Date`, `Priority`, `Newest`), and break tasks into expandable subtasks.
- **Swipe Gestures + Undo**: Swipe right to complete, swipe left to delete with an instant **Undo** SnackBar.
- **Smart Insights Dashboard**: Circular completion rate gauge, KPI cards, 7-day completion bar chart, and category/priority breakdowns.
- **Local Persistence**: Automatically saves tasks and theme preference via `shared_preferences` (no backend required).
- **Light / Dark / System Theme**: Material 3 Indigo palette with full dark mode support.

## Project Structure

```text
TaskMate/
├── lib/
│   ├── main.dart
│   ├── models/
│   │   └── task.dart
│   ├── providers/
│   │   └── task_provider.dart
│   ├── screens/
│   │   ├── add_edit_task_sheet.dart
│   │   ├── home_screen.dart
│   │   ├── insights_screen.dart
│   │   └── settings_screen.dart
│   ├── services/
│   │   └── task_storage_service.dart
│   ├── theme/
│   │   └── app_theme.dart
│   ├── utils/
│   │   └── smart_parser.dart
│   └── widgets/
│       ├── empty_state.dart
│       └── task_card.dart
├── test/
│   ├── smart_parser_test.dart
│   └── task_model_test.dart
├── analysis_options.yaml
├── pubspec.yaml
└── .gitignore
```

## Getting Started

1. Ensure Flutter SDK (`>= 3.3.0`) is installed.
2. From inside the `TaskMate` folder, generate platform runners if needed (only `lib/` and `test/` are pre-populated so the repo stays lightweight):
   ```bash
   flutter create . --project-name taskmate
   ```
   *(Say no to overwriting `lib/main.dart` and `pubspec.yaml`, or back them up first; alternatively copy `lib/`, `test/`, and `pubspec.yaml` into a fresh `flutter create taskmate` project.)*
3. Fetch dependencies and run:
   ```bash
   flutter pub get
   flutter test
   flutter run
   ```

## Pushing to GitHub (`NeSma237/TaskMate`)

Once you've reviewed the app and created an empty `TaskMate` repo on GitHub:

```bash
git init
git add .
git commit -m "Initial commit: TaskMate smart to-do list app"
git branch -M main
git remote add origin https://github.com/NeSma237/TaskMate.git
git push -u origin main
```
