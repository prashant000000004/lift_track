<div align="center">

# 🏋️ LiftTrack

### *Your Personal Strength & Workout Companion*

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web-green?style=for-the-badge)](https://flutter.dev)
[![License](https://img.shields.io/badge/License-MIT-blue?style=for-the-badge)](LICENSE)

> A cross-platform mobile application built with Flutter for tracking gym workouts,
> monitoring personal records, and visualizing strength progress over time.

</div>

---

## 📖 Table of Contents

- [Overview](#-overview)
- [Features](#-features)
- [Tech Stack](#-tech-stack)
- [Architecture](#-architecture)
- [Project Structure](#-project-structure)
- [Getting Started](#-getting-started)
- [Screenshots](#-screenshots)
- [Roadmap](#-roadmap)
- [Contributing](#-contributing)
- [Author](#-author)

---

## 🧠 Overview

**LiftTrack** is a cross-platform fitness tracking application that helps gym-goers log their exercises, track weights and reps, monitor personal records, and stay consistent with their training. Built entirely with Flutter, it runs natively on Android, iOS, and supports Flutter Web.

The app is designed around a minimal, distraction-free experience — letting athletes focus on their training while the app quietly records everything needed to measure real progress.

---

## ✨ Features

### 🏋️ Workout Logging
- Log exercises with sets, reps, and weight per session
- Add fully custom exercises tailored to your training style
- Organize workouts by muscle group or training type
- Built-in session timer to track total workout duration

### 📈 Progress Tracking
- Track personal records (PRs) for every exercise automatically
- Monitor volume, weight, and rep progression over time
- Weekly and monthly workout history at a glance
- Identify trends and plateaus in your training

### 📅 Workout Planner
- Create and save custom workout routines
- Schedule weekly training plans
- Quick-start a saved routine with a single tap

### 📊 Analytics & Stats
- Visual charts for strength progression per exercise
- Weekly workout frequency overview
- Total volume lifted (kg/lbs) tracked over time

### ⚙️ Personalization
- Switch between metric (kg) and imperial (lbs) units
- Light and Dark mode support
- Customizable rest timers between sets
- Fully offline-first — no internet required

---

## 🛠️ Tech Stack

| Layer | Technology | Purpose |
|---|---|---|
| UI Framework | **Flutter (Dart)** | Cross-platform mobile & web UI |
| State Management | **Provider / Riverpod** | Reactive state across the app |
| Local Database | **SQLite / Hive** | Offline-first data persistence |
| Charts | **fl_chart** | Progress visualization |
| Platforms | **Android, iOS, Web** | Cross-platform deployment |

---

## 🏗️ Architecture

LiftTrack follows a clean, layered architecture to keep the codebase maintainable and scalable:

```
┌─────────────────────────────────────┐
│        Presentation Layer           │
│     Screens & Widgets (Flutter)     │
└───────────────┬─────────────────────┘
                │
┌───────────────▼─────────────────────┐
│         Business Logic Layer        │
│    Providers / Controllers (State)  │
└───────────────┬─────────────────────┘
                │
┌───────────────▼─────────────────────┐
│           Data Layer                │
│     Repositories (Abstract Access)  │
└───────────────┬─────────────────────┘
                │
┌───────────────▼─────────────────────┐
│          Storage Layer              │
│      SQLite / Hive (Local DB)       │
└─────────────────────────────────────┘
```

**Key architectural decisions:**
- **Offline-first** — all data stored locally; no network dependency for core features
- **Separation of concerns** — UI, business logic, and data access are cleanly separated
- **Reactive UI** — state changes propagate automatically to relevant widgets
- **Modular screens** — each feature is self-contained and independently testable

---

## 🗂️ Project Structure

```
lift_track/
├── lib/
│   ├── main.dart                # App entry point
│   ├── models/                  # Data models (Exercise, Workout, Set, etc.)
│   ├── providers/               # State management (Provider / Riverpod)
│   ├── screens/
│   │   ├── home/                # Dashboard & overview
│   │   ├── workout/             # Active workout session
│   │   ├── history/             # Past sessions log
│   │   ├── progress/            # Charts & analytics
│   │   └── settings/            # App settings
│   ├── widgets/                 # Reusable UI components
│   ├── services/                # Business logic & data services
│   ├── database/                # Local DB setup & queries
│   └── utils/                   # Constants, helpers, extensions
├── assets/
│   ├── images/                  # Icons and graphics
│   └── exercises/               # Exercise data (JSON)
├── test/                        # Unit & widget tests
├── android/                     # Android native files
├── ios/                         # iOS native files
├── web/                         # Flutter Web support
└── pubspec.yaml                 # Dependencies & metadata
```

---

## 🚀 Getting Started

### Prerequisites

| Tool | Version | Link |
|---|---|---|
| Flutter SDK | 3.x stable | [flutter.dev](https://flutter.dev/docs/get-started/install) |
| Dart SDK | 3.x | Bundled with Flutter |
| Android Studio | Latest | [developer.android.com](https://developer.android.com/studio) |
| Xcode *(iOS only)* | 15+ | Mac App Store |

### Installation

**1. Clone the repository**
```bash
git clone https://github.com/prashant000000004/lift_track.git
cd lift_track/lift_track
```

**2. Install dependencies**
```bash
flutter pub get
```

**3. Verify your setup**
```bash
flutter doctor
```

**4. Run the app**
```bash
# On a connected device or emulator
flutter run

# Specific platforms
flutter run -d android
flutter run -d ios
flutter run -d chrome    # Flutter Web
```

### Building for Release

```bash
# Android APK
flutter build apk --release

# Android App Bundle (Play Store ready)
flutter build appbundle --release

# iOS (requires macOS + Xcode)
flutter build ios --release

# Flutter Web
flutter build web --release
```

---

## 📸 Screenshots

> *(Add screenshots here)*

| Dashboard | Active Workout | Exercise Log |
|---|---|---|
| ![Dashboard](#) | ![Workout](#) | ![Log](#) |

| Progress Charts | Workout History | Settings |
|---|---|---|
| ![Charts](#) | ![History](#) | ![Settings](#) |

---

## 🧪 Running Tests

```bash
# Run all tests
flutter test

# Generate coverage report
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

---

## 🔮 Roadmap

- [ ] Cloud sync & backup (Firebase / Supabase)
- [ ] Social features — share PRs and workout summaries
- [ ] AI-powered workout suggestions based on history
- [ ] Apple Health & Google Fit integration
- [ ] Wearable / smartwatch support
- [ ] Barcode scanner for gym equipment logging

---

## 🤝 Contributing

Contributions, issues, and feature requests are welcome!

**Steps to contribute:**

1. **Fork** the repository
2. **Create** a feature branch
   ```bash
   git checkout -b feature/your-feature-name
   ```
3. **Commit** with a clear message
   ```bash
   git commit -m "feat: describe your change"
   ```
4. **Push** to your fork
   ```bash
   git push origin feature/your-feature-name
   ```
5. **Open** a Pull Request and describe your changes

Please follow [Dart's effective style guide](https://dart.dev/guides/language/effective-dart/style) and ensure all tests pass before submitting.

---

## 🐛 Reporting Issues

Found a bug? [Open an issue](https://github.com/prashant000000004/lift_track/issues) with:
- A clear description of the problem
- Steps to reproduce it
- Your device model and OS version
- Relevant screenshots or error logs

---

## 📄 License

This project is licensed under the [MIT License](LICENSE) — free to use, modify, and distribute.

---

## 👨‍💻 Author

<div align="center">

**Prashant**

[![GitHub](https://img.shields.io/badge/GitHub-prashant000000004-181717?style=for-the-badge&logo=github)](https://github.com/prashant000000004)

*Passionate Flutter developer building cross-platform mobile experiences*

---

**⭐ If you found this project useful, consider leaving a star — it really helps!**

*Made with 💪 and Flutter*

</div>
