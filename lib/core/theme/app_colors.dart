// Purpose: Keeps the brand and semantic colors consistent across light and dark themes.
library;

import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  static const Color seed = Color(0xFF126B5F);
  static const Color accent = Color(0xFF1AAE9F);
  static const Color income = Color(0xFF16A34A);
  static const Color expense = Color(0xFFDC2626);
  static const Color warning = Color(0xFFF59E0B);

  static const Color lightBackground = Color(0xFFF5F7F7);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightMuted = Color(0xFFE8EFEE);

  static const Color darkBackground = Color(0xFF0E1516);
  static const Color darkCard = Color(0xFF182324);
  static const Color darkMuted = Color(0xFF1F2F31);
}
