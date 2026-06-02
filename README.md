# DreamStudy 🎓

> A gamified learning platform — lessons, videos, and tests, plus an AI generator and AI mentor, with rankings and head-to-head group duels.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black)
![Gemini](https://img.shields.io/badge/AI-Gemini-8E75B2?logo=googlegemini&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green)

DreamStudy makes self-study engaging: structured subject courses and video lessons, AI-generated practice and explanations, an AI mentor for instant help, and social gamification — rankings, group duels, and a smart feed — to keep learners coming back.

## ✨ Features
- 📚 Subject-by-subject **courses, videos, theory & tests**
- 🤖 **AI generator** + **AI mentor** (Gemini)
- 🏆 **Rankings** and head-to-head **group duels**
- ⏸️ Smart pause / feed to keep momentum
- 📴 Offline-friendly with Hive
- 🌐 Android, iOS, and web from one codebase

## 🛠️ Tech Stack
- **Language:** Dart
- **Framework:** Flutter
- **State:** Riverpod + freezed · **Routing:** go_router
- **Backend:** Firebase (Auth, Firestore, Realtime Database, Remote Config)
- **AI:** google_generative_ai (Gemini)
- **Local:** Hive, shared_preferences
- **Media:** youtube_player_flutter, cached_network_image

## 📁 Project Structure
```
lib/
├── core/         # theme, routing, services, constants
├── features/     # home, courses, videos, ai_generator, ai_mentor,
│                 # group_duel, ranking, feed, auth, profile …
├── landing/      # marketing landing (web)
├── admin/        # admin dashboard
└── main.dart     # student / admin entry points
```

## 🚀 Getting Started
```bash
flutter pub get
flutter run                       # development
flutter build apk --release       # / flutter build ipa
flutter build web --release       # then: firebase deploy --only hosting
```

---

<div align="center">

**Powered by [ARZUCODER](https://arzucoder.uz)** ⚡

</div>
