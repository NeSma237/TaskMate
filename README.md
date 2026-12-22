# TaskMate – Smart To-Do List App

**Alexandria National University — Faculty of Computer and Information**  
Production-quality, multi-screen **Flutter / Dart** mobile application backed by **Firebase (Auth, Cloud Firestore, Storage)**, integrated with **two live external REST APIs**, and enhanced with **real-time team chat** and **strict security rules**.

## Key Features

### Core Mandatory Requirements
- **Multi-Screen Material 3 UI (`6` connected screens + modal editor)**:
  - `AuthScreen` (Sign In, Sign Up, Password Reset, Demo Mode)
  - `HomeScreen / Tasks Tab` (Smart Focus banner, search, filters, sorting, swipe gestures + Undo)
  - `ExploreHubScreen` (Live Weather & City Search + Upcoming Public Holidays)
  - `InsightsScreen` (Completion gauge, KPI cards, 7-day bar chart, breakdowns)
  - `ChatScreen` (Bonus: Real-Time Team Chat)
  - `SettingsScreen` (Profile, sync badge, theme switcher, syntax guide, sign out)
  - `AddEditTaskSheet` (Smart Quick-Add parser, subtasks, Firebase Storage image attachments)
- **Full Firebase Integration**:
  - **Firebase Authentication** (`firebase_auth`): Email/password Sign-Up, Sign-In, Password Reset, Sign-Out, and `authStateChanges()`.
  - **Cloud Firestore** (`cloud_firestore`): Real-time per-user task streams (`users/{uid}/tasks/{taskId}`) with **offline persistence enabled**.
  - **Firebase Storage** (`firebase_storage`): Image/file task attachments stored under `users/{uid}/tasks/{taskId}/{fileName}`.
- **Live External REST APIs (`http`)**:
  - **Open-Meteo Geocoding & Weather Forecast API** — City search, current weather, 5-day forecast, and weather-aware smart task suggestions.
  - **Nager.Date Public Holidays API** — Upcoming holidays by country (default: Egypt `EG`) with one-tap **Add to Tasks**.
  - Strongly typed `fromJson` Dart models (`WeatherReport`, `DailyForecast`, `CityLocation`, `PublicHoliday`).
  - Graceful **loading, empty, timeout, offline, and server error** handling with **Retry** buttons.
- **Clean State Management**: `Provider` (`MultiProvider` with `AuthProvider`, `TaskProvider`, `ExternalApiProvider`, `ChatProvider`).

### Advanced Bonus Features
1. **Real-Time Team Chat**: Live group messaging backed by Cloud Firestore streams (`chat_rooms/general/messages`).
2. **Advanced Firebase Architecture**: Production-ready `firestore.rules`, `storage.rules`, and Firestore offline persistence synchronization.
3. **Smart Task Engine**: Natural-language quick-add parser (`Submit report tomorrow !urgent #study 45m`) and deterministic urgency scoring (`Smart Score`).

## Folder Structure

```text
TaskMate/
├── lib/
│   ├── main.dart
│   ├── firebase_options.dart        # Safe template (run flutterfire configure)
│   ├── models/
│   │   ├── task.dart
│   │   ├── weather_model.dart
│   │   ├── holiday_model.dart
│   │   └── chat_message.dart
│   ├── providers/
│   │   ├── auth_provider.dart
│   │   ├── task_provider.dart
│   │   ├── external_api_provider.dart
│   │   └── chat_provider.dart
│   ├── services/
│   │   ├── firebase_auth_service.dart
│   │   ├── firestore_task_service.dart
│   │   ├── firebase_storage_service.dart
│   │   ├── firestore_chat_service.dart
│   │   ├── external_api_service.dart
│   │   └── task_storage_service.dart
│   ├── screens/
│   │   ├── auth_screen.dart
│   │   ├── home_screen.dart
│   │   ├── add_edit_task_sheet.dart
│   │   ├── explore_hub_screen.dart
│   │   ├── insights_screen.dart
│   │   ├── chat_screen.dart
│   │   └── settings_screen.dart
│   ├── widgets/
│   │   ├── task_card.dart
│   │   └── empty_state.dart
│   ├── theme/
│   │   └── app_theme.dart
│   └── utils/
│       └── smart_parser.dart
├── test/
│   ├── smart_parser_test.dart
│   └── task_model_test.dart
├── firestore.rules
├── storage.rules
├── pubspec.yaml
├── analysis_options.yaml
└── .gitignore
```

## Setup & Running Locally

1. Generate platform runners if not already present:
   ```bash
   flutter create . --project-name taskmate
   ```
   *(Keep the included `lib/`, `test/`, and `pubspec.yaml`.)*
2. Connect your own Firebase project (do **not** commit real keys):
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   *(Enable Email/Password Auth, Cloud Firestore, and Firebase Storage in the Firebase Console, then deploy `firestore.rules` and `storage.rules`.)*
3. Install dependencies, run tests, and launch:
   ```bash
   flutter pub get
   flutter test
   flutter run
   ```
4. Build an installable Android APK:
   ```bash
   flutter build apk --release
   ```

> **Demo Mode Note**: If `lib/firebase_options.dart` still holds template placeholders, TaskMate starts cleanly with a **Continue in Demo Mode** button so the full UI, smart parser, live weather/holidays APIs, insights dashboard, and local team chat preview work immediately.
