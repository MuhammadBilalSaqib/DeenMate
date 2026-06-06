# DeenMate - Islamic Spiritual Companion

A Flutter-based Islamic spiritual companion app that helps Muslims build consistent Islamic habits through challenges, prayer tracking, Quran reading, and dhikr.

## Features

### 🕌 Prayer Times
- Real-time prayer times using AlAdhan API
- Next prayer countdown
- Prayer time notifications (optional)

### 📖 Quran Reading
- Daily Quran reading challenges
- Ayah of the Day from AlQuran Cloud API
- Verse-by-verse reading with translation

### 🎯 6 Spiritual Challenges
1. **Fajr Warrior** (7 days) - Build Fajr prayer consistency
2. **Quran Starter** (10 days) - Develop Quran reading habit
3. **Salah Tracker** (10 days) - Pray all 5 daily prayers on time
4. **Dhikr Builder** (12 days) - Build morning/evening adhkar routine
5. **Sadaqah & Kindness** (14 days) - Cultivate generosity and kindness
6. **30-Day Ramadan Prep** (15 days) - Complete Ramadan preparation

### 🏆 Progress Tracking
- Day streaks and XP points
- Spiritual milestones
- Achievement badges
- Level progression system

### 👤 User Profile
- Firebase authentication
- Personal stats and progress
- App settings (dark mode, notifications)
- Community integration

## Tech Stack

- **Framework**: Flutter (Dart)
- **Backend**: Firebase (Auth, Firestore)
- **Local Storage**: SQLite (sqflite)
- **APIs**: 
  - AlAdhan API (Prayer times)
  - AlQuran Cloud API (Quran text)
- **State Management**: Repository pattern

## Project Structure

```
lib/
├── core/
│   ├── constants/      # App assets and strings
│   ├── database/       # Database helpers
│   ├── theme/          # App theming
│   └── widgets/        # Reusable widgets
├── data/
│   ├── models/         # Data models
│   ├── repositories/    # Repository layer
│   ├── services/       # API services
│   └── dummy/          # Dummy data (development)
├── screens/
│   ├── auth/           # Login, Signup, Forgot Password
│   ├── challenges/     # 6 challenge screens
│   ├── home/           # Home dashboard
│   ├── main_nav/       # Bottom navigation
│   ├── onboarding/     # Onboarding screens
│   ├── profile/        # User profile
│   ├── progress/       # Progress tracking
│   └── splash/         # Splash screen
├── services/           # Challenge service
├── helpers/            # Database helpers
└── main.dart           # App entry point
```

## Getting Started

### Prerequisites
- Flutter SDK (^3.10.7)
- Firebase project
- Android Studio / VS Code

### Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/deenmate1.git
cd deenmate1
```

2. Install dependencies:
```bash
flutter pub get
```

3. Configure Firebase:
   - Create a Firebase project
   - Add Android/iOS apps in Firebase console
   - Download and add `google-services.json` (Android) or `GoogleService-Info.plist` (iOS)
   - Run `flutterfire configure` to generate `firebase_options.dart`

4. Run the app:
```bash
flutter run
```

## Configuration

### API Configuration
- Prayer times: Uses AlAdhan API (no API key required)
- Quran text: Uses AlQuran Cloud API (no API key required)

### Firebase Collections
```
users/
  {uid}/
    - name: String
    - email: String
    - joinedAt: Timestamp
    - level: String
    - rank: String
    - dayStreak: Number
    - totalPoints: Number
    - prayerNotifications: Boolean
    - challengeReminders: Boolean
    - darkMode: Boolean
    challenges/
      {challengeId}/
        - challengeId: Number
        - challengeName: String
        - currentDay: Number
        - totalDays: Number
        - streak: Number
        - lastCompletedDate: String
        - isCompletedToday: Number
        - isChallengeCompleted: Number
        - needsSync: Number
        - syncedAt: Timestamp
    progress/
      main/
        - dayStreak: Number
        - totalPoints: Number
        - level: String
        - rank: String
        - challengesCompleted: Number
        - totalChallenges: Number
        - milestones: Map
        - unlockedBadges: List
```

## Features to Complete

- [ ] Complete prayer notification system
- [ ] Add more Quran reading features (bookmarks, tafsir)
- [ ] Implement community features
- [ ] Add more achievements and badges
- [ ] Enhance progress visualization
- [ ] Add offline mode improvements
- [ ] Write comprehensive tests

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- AlAdhan API for prayer times
- AlQuran Cloud API for Quran text
- Firebase for backend services
- Flutter team for the amazing framework
