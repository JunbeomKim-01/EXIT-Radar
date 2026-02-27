import 'package:flutter/material.dart';

const Color iosBg = Color(0xFFF2F2F7);
const Color iosCard = Color(0xFFFFFFFF);
const Color iosBlue = Color(0xFF007AFF);
const Color iosRed = Color(0xFFFF3B30);
const Color iosOrange = Color(0xFFFF9500);
const Color iosGreen = Color(0xFF34C759);
const Color textMain = Color(0xFF000000);
const Color textSub = Color(0xFF8E8E93);

ThemeData buildExitRadarTheme() {
  return ThemeData(
    scaffoldBackgroundColor: iosBg,
    useMaterial3: true,
    fontFamily: 'Pretendard', // optional; add to pubspec if you have it
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xCCF2F2F7),
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
  );
}
