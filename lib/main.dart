import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const GigWorkDollarTrackerApp());
}

class GigWorkDollarTrackerApp extends StatefulWidget {
  const GigWorkDollarTrackerApp({super.key});

  @override
  State<GigWorkDollarTrackerApp> createState() =>
      _GigWorkDollarTrackerAppState();
}

class _GigWorkDollarTrackerAppState extends State<GigWorkDollarTrackerApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      if (_themeMode == ThemeMode.dark) {
        _themeMode = ThemeMode.light;
      } else {
        _themeMode = ThemeMode.dark;
      }
    });
  }

  // DoorDash Inspired Palette
  static const Color doorDashRed = Color(0xFFFF3008);
  static const Color doorDashTeal = Color(0xFF00875A);
  static const Color doorDashDarkBg = Color(0xFF121212);
  static const Color doorDashDarkSurface = Color(0xFF1E1E1E);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GigWork Dollar Tracker',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF9F9F9),
        colorScheme: ColorScheme.fromSeed(
          seedColor: doorDashRed,
          primary: doorDashRed,
          onPrimary: Colors.white,
          primaryContainer: const Color(0xFFFFECE8),
          onPrimaryContainer: const Color(0xFF800E00),
          secondary: doorDashTeal,
          onSecondary: Colors.white,
          secondaryContainer: const Color(0xFFE6F4EA),
          onSecondaryContainer: const Color(0xFF003823),
          surface: Colors.white,
          onSurface: const Color(0xFF191919),
          surfaceContainerHighest: const Color(0xFFF2F2F2),
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF191919),
          elevation: 0,
          scrolledUnderElevation: 1,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFFEEEEEE), width: 1),
          ),
          margin: EdgeInsets.zero,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: doorDashRed,
            foregroundColor: Colors.white,
            elevation: 0,
            textStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF6F6F6),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE8E8E8), width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: doorDashRed, width: 2),
          ),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: doorDashDarkBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: doorDashRed,
          primary: doorDashRed,
          onPrimary: Colors.white,
          primaryContainer: const Color(0xFF4A0A00),
          onPrimaryContainer: const Color(0xFFFFDAD4),
          secondary: doorDashTeal,
          surface: doorDashDarkSurface,
          onSurface: const Color(0xFFE3E3E3),
          surfaceContainerHighest: const Color(0xFF2C2C2C),
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: doorDashDarkSurface,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: doorDashDarkSurface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFF333333), width: 1),
          ),
          margin: EdgeInsets.zero,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: doorDashRed,
            foregroundColor: Colors.white,
            elevation: 0,
            textStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF2A2A2A),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF3D3D3D), width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: doorDashRed, width: 2),
          ),
        ),
      ),
      home: HomeScreen(
        onToggleTheme: _toggleTheme,
        isDarkMode: _themeMode == ThemeMode.dark ||
            (_themeMode == ThemeMode.system &&
                MediaQuery.platformBrightnessOf(context) == Brightness.dark),
      ),
    );
  }
}
