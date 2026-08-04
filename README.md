# 📝 Professional Task Manager

A full-featured **Task Management** application built with Flutter and Firebase, developed as a professional-grade assignment demonstrating clean architecture, real-time data synchronization, and a polished Material 3 UI.

---

## ✨ Features

### 🔐 Authentication
- User Registration with name, email & password
- Secure Email/Password Sign-In via Firebase Auth
- User Logout with session cleanup
- Friendly, human-readable error messages (invalid email, wrong password, account not found, etc.)

### ✅ Task Management
- **Create** tasks with title, description, category, priority, and due date
- **Edit** existing tasks via a smooth bottom sheet form
- **Delete** tasks with a confirmation dialog
- **Mark tasks complete/incomplete** with a single tap checkbox
- **Due date picker** with a native calendar UI
- **Priority levels** — Low, Medium, High

### 🗂️ Categories
- Personal
- Work
- Study
- Custom

### 🔍 Search & Filtering
- **Live search** across task titles and descriptions
- **Filter by category** (All / Personal / Work / Study / Custom)
- **Filter by status** (All / Pending / Completed)
- **Sort by** Due Date, Priority, or Title

### ☁️ Firebase Integration
- **Firebase Authentication** — secure user management
- **Cloud Firestore** — per-user task storage under `users/{uid}/tasks`
- **Firestore CRUD** — full Create, Read, Update, Delete operations
- Graceful **demo mode fallback** when Firebase is unavailable

### 🎨 User Interface
- Material 3 design with Indigo color scheme
- Responsive layout (works on mobile, tablet, and web)
- Dashboard summary cards (Pending / Completed / High Priority)
- Loading indicators during async operations
- Empty state screen when no tasks match filters
- Pull-to-refresh support
- Confirmation dialogs before destructive actions

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter (Dart) |
| UI | Material 3 |
| Authentication | Firebase Authentication |
| Database | Cloud Firestore |
| State Management | Stateful Widgets + Service Injection |
| Architecture | Clean Architecture (Abstract Services + Implementations) |

---

## 📁 Project Structure

```
lib/
├── main.dart                        # App entry point & root widget
├── firebase_options.dart            # Firebase platform configuration
│
├── models/
│   └── task_model.dart              # TaskModel with Firestore serialization
│
├── screens/
│   ├── auth_screen.dart             # Login & Registration screen
│   └── home_screen.dart             # Dashboard with task list & filters
│
├── services/
│   ├── auth_service.dart            # Abstract AuthService + DemoAuthService
│   ├── firebase_auth_service.dart   # Firebase Auth implementation
│   ├── task_service.dart            # Abstract TaskService + DemoTaskService
│   └── firebase_task_service.dart   # Firestore CRUD implementation
│
└── widgets/
    ├── empty_state.dart             # Reusable empty state widget
    └── task_form_sheet.dart         # Create / Edit task bottom sheet
```

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (>= 3.10.0)
- A [Firebase](https://console.firebase.google.com) project with:
  - **Email/Password Authentication** enabled
  - **Cloud Firestore** database created

### 1. Clone the Repository
```bash
git clone https://github.com/YOUR_USERNAME/YOUR_REPO_NAME.git
cd YOUR_REPO_NAME
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Configure Firebase

Update `lib/firebase_options.dart` with your Firebase project credentials:

```dart
static const FirebaseOptions web = FirebaseOptions(
  apiKey: 'YOUR_API_KEY',
  authDomain: 'YOUR_PROJECT.firebaseapp.com',
  projectId: 'YOUR_PROJECT_ID',
  storageBucket: 'YOUR_PROJECT.firebasestorage.app',
  messagingSenderId: 'YOUR_SENDER_ID',
  appId: 'YOUR_APP_ID',
);
```

You can find these values in your Firebase Console → Project Settings → General → Your apps.

### 4. Set Firestore Security Rules

In Firebase Console → Firestore → **Rules**, apply:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/tasks/{taskId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

### 5. Run the App

```bash
# Web
flutter run -d chrome

# Windows Desktop
flutter run -d windows

# Android
flutter run -d android
```

---

## 🏗️ Architecture

This project follows **Clean Architecture** principles with a service abstraction layer:

```
AuthScreen / HomeScreen
        │
        ▼
  AuthService (abstract)          TaskService (abstract)
        │                                │
        ├── DemoAuthService              ├── DemoTaskService
        └── FirebaseAuthService          └── FirebaseTaskService
```

- **Abstract interfaces** make services swappable and testable
- **Demo implementations** allow the app to run without Firebase (offline mode)
- **Firebase implementations** are injected at runtime when credentials are valid
- **Dependency injection** via constructor parameters (no global singletons)

---

## 🧪 Testing

```bash
flutter test
```

Widget tests are located in `test/widget_test.dart` and validate:
- Auth screen renders correctly
- App accepts injected demo services

---

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  firebase_core: ^4.13.0
  firebase_auth: ^6.5.7
  cloud_firestore: ^6.8.0
```

---

## 📄 License

This project was developed as part of a university assignment.  
© 2026 — All rights reserved.
