import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

/// Fence Calculator & Estimator — Milestone 1.
///
/// Offline fence material calculator with saved projects.
/// No ads, no Firebase, no backend, no login in M1.
void main() {
  runApp(const FenceCalculatorApp());
}

class FenceCalculatorApp extends StatelessWidget {
  const FenceCalculatorApp({super.key});

  // Dark green header #1B5E20, white background, dark text.
  static const Color _headerGreen = Color(0xFF1B5E20);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fence Calculator & Estimator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _headerGreen,
          primary: _headerGreen,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: _headerGreen,
          foregroundColor: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: _headerGreen,
            foregroundColor: Colors.white,
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: _headerGreen,
          foregroundColor: Colors.white,
        ),
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
