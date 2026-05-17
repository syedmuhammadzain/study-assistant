import 'package:flutter/material.dart';
import 'home_screen.dart';

void main() {
  runApp(const StudyAssistantApp());
}

class StudyAssistantApp extends StatelessWidget {
  const StudyAssistantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Study Assistant',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF7C3AED),
          secondary: Color(0xFF06B6D4),
          surface: Color(0xFF12122A),
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: Color(0xFFEEEEFF),
        ),
        scaffoldBackgroundColor: const Color(0xFF080818),
      ),
      home: const HomeScreen(),
    );
  }
}
