import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryGreen = Color(0xFF4CAF50);
  static const Color warningYellow = Color(0xFFFFC107);
  static const Color dangerRed = Color(0xFFF44336);
  static const Color lightGray = Color(0xFFF5F5F5);
  static const Color darkText = Color(0xFF212121);

  // Traffic light colors for nutrients
  static const Color good = Color(0xFF4CAF50); // Low sugar/fat
  static const Color moderate = Color(0xFFFFC107); // Medium
  static const Color bad = Color(0xFFF44336); // High
}

class AppStrings {
  static const String appName = 'NutriHealth Scanner';
  static const String searchHint = 'Enter product name...';
  static const String scanButton = 'Scan Barcode';
  static const String searchButton = 'Search';
  static const String healthScore = 'Health Score';
  static const String per100g = 'per 100g';
  static const String perPackage = 'per Package';
  static const String totalSugar = 'Total Sugar';
  static const String totalFat = 'Total Fat';
  static const String totalSodium = 'Total Sodium';
}
