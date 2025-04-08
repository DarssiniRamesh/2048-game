# 2048 Game - Flutter Implementation

[![Flutter Version](https://img.shields.io/badge/Flutter-3.6.1-blue.svg)](https://flutter.dev/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

A modern implementation of the classic 2048 puzzle game built with Flutter, featuring smooth animations, accessibility support, and cross-platform compatibility.

## 🎮 Features

- **Classic 2048 Gameplay**: Merge tiles with the same numbers to reach 2048
- **Smooth Animations**: Polished tile movements and merging animations
- **Gesture Controls**: Intuitive swipe controls for tile movement
- **Score Tracking**: Real-time score updates and high score persistence
- **Game State Management**: Automatic save and restore of game progress
- **Accessibility Support**: Built-in accessibility features for inclusive gaming
- **Cross-Platform**: Works seamlessly on Android and iOS
- **Modern UI**: Clean and responsive material design interface

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (^3.6.1)
- Dart SDK (^3.6.1)
- Android Studio / VS Code with Flutter extensions
- Android SDK / Xcode (for mobile deployment)

### Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/2048-game.git
   cd 2048-game/main_component
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run the app:
   ```bash
   flutter run
   ```

## 🎯 Development

### Project Structure

```
main_component/
├── lib/           # Source code
├── test/          # Test files
├── web/           # Web-specific files
└── pubspec.yaml   # Project configuration
```

### Key Dependencies

- **provider**: ^6.0.5 (State management)
- **sqflite**: ^2.3.0 (Local database)
- **shared_preferences**: ^2.2.0 (Local storage)
- **flutter_secure_storage**: ^8.1.0 (Secure storage)

### Running Tests

Execute the test suite:
```bash
flutter test
```

## 🎨 UI/UX Features

- Responsive grid layout
- Color-coded tiles
- Score and high score display
- Game over and win states
- Settings menu for customization

## 🔒 Security

- Secure storage for game data
- Protected user preferences
- Safe state management

## 🌟 Accessibility

- Screen reader support
- High contrast mode
- Customizable text scaling
- Gesture alternatives

## 📱 Platform Support

- Android 6.0 (API level 23) or higher
- iOS 12 or higher

## 🔄 State Management

The app uses Provider for state management, offering:
- Centralized game state
- Efficient updates
- Predictable state changes

## 💾 Storage

- **Local Database**: SQLite for game statistics
- **Preferences**: SharedPreferences for settings
- **Secure Storage**: Flutter Secure Storage for sensitive data

## 🚧 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Original 2048 game by Gabriele Cirulli
- Flutter and Dart teams
- Contributors and testers

## 📞 Support

For support, please open an issue in the GitHub repository or contact the development team.

---

Built with ❤️ using Flutter