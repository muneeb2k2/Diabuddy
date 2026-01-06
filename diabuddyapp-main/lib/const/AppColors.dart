import 'package:flutter/material.dart';

// App Colors Class - Calm Clinical Blue Theme
class AppColors {
  // Primary Blues
  static const Color primaryNavy = Color(0xFF1E3A8A);
  static const Color primarySkyBlue = Color(0xFF7DD3FC);
  static const Color softSkyBlue = Color(0xFFBAE6FD);
  static const Color lightBlue = Color(0xFFE0F2FE);

  // Neutrals
  static const Color white = Color(0xFFFFFFFF);
  static const Color lightGrey = Color(0xFFF1F5F9);
  static const Color mediumGrey = Color(0xFF94A3B8);
  static const Color darkGrey = Color(0xFF475569);

  // Pastel Wellness Accents (for friendly elements)
  static const Color pastelMint = Color(0xFFBBF7D0);
  static const Color pastelLavender = Color(0xFFDDD6FE);
  static const Color pastelPeach = Color(0xFFFED7AA);

  // Add these missing pastel colors:
  static const Color pastelOrange = Color(0xFFFFB366);
  static const Color pastelPurple = Color(0xFFB794F4);
  static const Color pastelYellow = Color(0xFFFEF3C7);

  // Functional Colors
  static const Color success = Color(0xFF22C55E);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryNavy, Color(0xFF2563EB)],
  );

  static const LinearGradient lightGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [lightBlue, white],
  );
}