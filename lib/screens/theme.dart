import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF4CAF50); // green
  static const Color accent = Color(0xFF2196F3); // blue
  static const Color background = Color(0xFFF5F5F5);
  static const Color correct = Colors.green;
  static const Color incorrect = Colors.red;
  static const double borderRadius = 12.0;

  static ButtonStyle elevatedStyle({Color? bg}) => ElevatedButton.styleFrom(
        backgroundColor: bg ?? primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      );
}
