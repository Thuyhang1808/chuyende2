import 'package:flutter/material.dart';
import 'screens/config_screen.dart';

void main() {
  runApp(const GameConfigApp());
}

class GameConfigApp extends StatelessWidget {
  const GameConfigApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Game Đố Vui',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5B8DEF),
        ),
        useMaterial3: true,
      ),
      home: const ConfigScreen(),
    );
  }
}
