import 'package:flutter/material.dart';

/// Responsive helper (ratio-based + clamp)
class R {
  final Size size;
  final double textScale;

  R(BuildContext context)
      : size = MediaQuery.sizeOf(context),
        textScale = MediaQuery.textScaleFactorOf(context);

  double vw(double p) => size.width * p;
  double vh(double p) => size.height * p;
  double vs(double p) => size.shortestSide * p;

  double c(double v, double min, double max) => v.clamp(min, max).toDouble();

  double get px => c(vw(0.05), 16, 24);
  double get py => c(vh(0.014), 10, 16);

  double get gapS => c(vh(0.012), 8, 14);
  double get gapM => c(vh(0.02), 12, 20);
  double get gapL => c(vh(0.03), 18, 28);

  double get radiusM => c(vs(0.045), 16, 24);
  double get radiusL => c(vs(0.06), 20, 30);

  double sp(double base) {
    final scaled = base * vs(0.0026);
    final limited = c(scaled, base * 0.9, base * 1.25);
    final ts = textScale.clamp(0.9, 1.2);
    return limited * ts;
  }
}
