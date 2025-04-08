import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Import providers
import 'providers/game_provider.dart';
import 'providers/score_provider.dart';
import 'providers/settings_provider.dart';

// Import screens
import 'screens/game_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GameProvider()),
        ChangeNotifierProvider(create: (_) => ScoreProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: const Game2048App(),
    ),
  );
}

class Game2048App extends StatelessWidget {
  const Game2048App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '2048 Game',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFF2B179), // 2048 game primary color (orange)
          primary: const Color(0xFFF2B179),
          secondary: const Color(0xFFEDCF72), // Yellow tone
          tertiary: const Color(0xFFF59563), // Orange tone
          surfaceContainerHighest: const Color(0xFFFAF8EF), // Beige background
          surface: const Color(0xFFBBADA0), // Board color
          brightness: Brightness.light,
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: Color(0xFF776E65), // Dark text color for 2048 game
          ),
          bodyLarge: TextStyle(
            fontSize: 18,
            color: Color(0xFF776E65),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFAF8EF),
          foregroundColor: Color(0xFF776E65),
          elevation: 0,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFF2B179),
          primary: const Color(0xFFF2B179),
          secondary: const Color(0xFFEDCF72),
          tertiary: const Color(0xFFF59563),
          surfaceContainerHighest: const Color(0xFF1E1E1E), // Dark background
          surface: const Color(0xFF2D2D2D), // Dark board color
          brightness: Brightness.dark,
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: Color(0xFFEEE4DA), // Light text color for dark mode
          ),
          bodyLarge: TextStyle(
            fontSize: 18,
            color: Color(0xFFEEE4DA),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1E1E1E),
          foregroundColor: Color(0xFFEEE4DA),
          elevation: 0,
        ),
      ),
      themeMode: ThemeMode.system, // Use system theme by default
      home: const GameScreen(),
    );
  }
}