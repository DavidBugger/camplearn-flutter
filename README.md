# CampLearn Flutter

CampLearn is an offline-first learning platform designed specifically for IDP (Internally Displaced Persons) camps. The application ensures that learners in remote areas with poor or no internet connectivity have continuous access to quality educational content, assessments, and progress tracking.

## Features

- Offline-First Architecture: Core functionalities and learning materials are accessible without an active internet connection.
- Local Storage & Synchronization: Utilizes Sqflite and Hive for local caching. A background sync service with retry logic ensures data is pushed to the server once connectivity is restored.
- Course & Lesson Management: Browse camps, enroll in courses, and access video/text lessons with automated progress tracking.
- Interactive Quizzes: Multi-choice quiz engine with timers, automated scoring, and detailed result breakdowns.
- Gamification: Earn XP, level up, unlock badges, and compete on camp-scoped leaderboards to stay motivated.
- Adaptive UI: A responsive bottom navigation shell that adapts to various screen sizes.
- Role-Based Access: Includes an admin dashboard for managing camps, courses, and lesson content.
- Offline Authentication: Supports secure offline login using cached credentials.

## Technology Stack

- Framework: Flutter
- State Management: Riverpod & Provider
- Routing: GoRouter
- Networking: Dio & Retrofit
- Local Storage: Sqflite, Hive, Flutter Secure Storage
- UI Components: Fl_chart, Lottie, Cached Network Image, Shimmer

## Getting Started

### Prerequisites

- Flutter SDK (>=3.0.0 <4.0.0)
- Dart SDK
- Android Studio or VS Code with Flutter extensions
- An IDE configured for iOS/Android development

### Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/DavidBugger/camplearn-flutter.git
   ```

2. Navigate to the project directory:
   ```bash
   cd camplearn-flutter
   ```

3. Install dependencies:
   ```bash
   flutter pub get
   ```

4. Run code generation (for Riverpod, Freezed, and Retrofit):
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

5. Run the application:
   ```bash
   flutter run
   ```

## Architecture

The project follows a feature-first architecture to maintain separation of concerns:
- core/: Contains shared utilities, constants, models, global widgets, and base services.
- features/: Contains standalone feature modules (auth, camps, courses, lessons, quizzes, sync, gamification, profile, admin). Each feature module encapsulates its own UI, state, and specific logic.

## Testing

To run the widget and unit tests for the authentication, quiz, and lesson modules:
```bash
flutter test
```
