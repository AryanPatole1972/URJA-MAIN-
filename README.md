# URJA 2026 - NIT Jamshedpur Sports Festival App

A comprehensive Flutter application for managing the URJA 2026 sports festival at NIT Jamshedpur with Firebase real-time database integration and advanced admin panel.

## 🚀 Features

### 🔥 Firebase Integration
- **Real-time Database** - Live score updates and match management
- **Firebase Authentication** - Secure admin panel access
- **Cloud Firestore** - Tournament data management
- **Real-time Notifications** - Global admin notifications

### 🎯 Admin Panel Features
- **Secure Authentication** - Admin login system
- **Dashboard** - Overview of matches, teams, and statistics
- **Match Management** - Create and manage matches with real-time updates
- **Live Score Updates** - Real-time score management system
- **Team Management** - Team creation, editing, and player management
- **Global Notifications** - Send notifications to all users
- **Settings & Analytics** - System management and data backup

### 📱 User Features
- **Dashboard** - Quick overview of sports festival
- **Teams** - View all participating teams and players
- **Schedule** - Match schedules with live updates
- **Live Scores** - Real-time score updates via Firebase
- **History** - Past match results and statistics
- **Gallery** - Event photos and highlights

### 🎨 Enhanced UI/UX
- **Material Design 3** - Latest design system
- **Google Fonts** - Modern typography (Poppins & Roboto)
- **Smooth Animations** - Using animate_do and flutter_staggered_animations
- **Gradient Designs** - Beautiful color schemes
- **Responsive Layout** - Works on all screen sizes
- **Dark Mode Support** - System-based theme switching

## 🛠️ Tech Stack
- **Flutter** - Cross-platform mobile framework
- **Firebase Core** - Firebase initialization
- **Firebase Realtime Database** - Real-time data synchronization
- **Firebase Auth** - User authentication
- **Cloud Firestore** - NoSQL database
- **Provider** - State management
- **SharedPreferences** - Local storage
- **Google Fonts** - Typography
- **Animate Do** - Smooth animations

## 📦 Dependencies
```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  http: ^1.1.0
  shared_preferences: ^2.2.2
  provider: ^6.1.1
  flutter_local_notifications: ^17.0.0
  image_picker: ^1.0.4
  path_provider: ^2.1.1
  
  # Firebase
  firebase_core: ^2.24.2
  firebase_database: ^10.4.0
  firebase_auth: ^4.15.3
  cloud_firestore: ^4.13.6
  
  # UI/UX
  google_fonts: ^6.1.0
  animate_do: ^3.1.2
  shimmer: ^3.0.0
  flutter_staggered_animations: ^1.1.1
```

## 🚀 Getting Started

### Prerequisites
1. Flutter SDK (latest version)
2. Android Studio / VS Code
3. Firebase project setup
4. Android/iOS development environment

### Installation
1. Clone the repository
```bash
git clone <repository-url>
cd urja_2026_fresh
```

2. Install dependencies
```bash
flutter pub get
```

3. Configure Firebase
- Add your `google-services.json` file to `android/app/`
- Update package name in `android/app/build.gradle.kts`
- Ensure Firebase project is properly configured

4. Run the app
```bash
flutter run
```

## 🔐 Admin Panel Access
- **Default Admin Credentials** (for demo):
  - Email: `admin@urja.com`
  - Password: `password123`

## 📁 Project Structure
```
lib/
├── main.dart                 # Main app entry point with Firebase integration
├── models/                   # Data models (Team, Match, etc.)
├── services/                 # Firebase services and API calls
├── providers/               # State management providers
├── screens/                 # App screens and pages
├── widgets/                 # Reusable UI components
└── utils/                   # Utility functions and constants
```

## 🔥 Firebase Configuration

### Database Structure
```
matches/
  matchId/
    - id: String
    - sport: String
    - dateTime: String
    - team1: String
    - team2: String
    - status: String
    - venue: String

liveScores/
  matchId/
    - team1Score: String
    - team2Score: String
    - status: String
    - lastUpdate: Timestamp

teams/
  teamId/
    - name: String
    - sport: String
    - players: Number
    - captain: String
    - contact: String
```

## 🎯 Key Features Implementation

### Real-time Live Scores
```dart
// Listen to live score updates
FirebaseService.getLiveScoreStream(matchId).listen((event) {
  // Update UI with real-time scores
});

// Update scores from admin panel
await FirebaseService.updateLiveScore(matchId, team1Score, team2Score, status);
```

### Admin Panel Management
- Create matches with complete details
- Update live scores in real-time
- Manage teams and player information
- Send global notifications to users
- View analytics and system statistics

## 🚀 Upcoming Features
- [ ] Push notifications
- [ ] Social media integration
- [ ] Live streaming links
- [ ] Player statistics
- [ ] Tournament brackets
- [ ] Photo sharing
- [ ] QR code check-ins
- [ ] Weather integration

## 📱 Screenshots
*Screenshots will be added after the first successful build*

## 🤝 Contributing
1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## 📄 License
This project is licensed under the MIT License - see the LICENSE file for details.

## 👥 Team
**URJA 2026 Development Team**
- NIT Jamshedpur Sports Committee
- Flutter Development Team

## 📞 Support
For any queries or support, please contact:
- Email: support@nitjsr.ac.in
- Website: https://nitjsr.ac.in

---
**Built with ❤️ for URJA 2026 - NIT Jamshedpur Sports Festival**
