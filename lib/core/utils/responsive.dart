import 'package:flutter/material.dart';

class Responsive {
  static double width(BuildContext context) => MediaQuery.of(context).size.width;
  static double height(BuildContext context) => MediaQuery.of(context).size.height;

  /// Percent-based Width (e.g. Responsive.w(context, 50) = 50% of screen width)
  static double w(BuildContext context, double percent) {
    return width(context) * (percent / 100);
  }

  /// Percent-based Height
  static double h(BuildContext context, double percent) {
    return height(context) * (percent / 100);
  }

  /// Responsive Font Size
  static double sp(BuildContext context, double fontSize) {
    double scaleFactor = width(context) / 375.0; // Standard mobile width base
    if (scaleFactor > 1.2) scaleFactor = 1.2;    // Limit max scaling for tablets
    return fontSize * scaleFactor;
  }

  /// Device Type Check
  static bool isTablet(BuildContext context) {
    return width(context) >= 600;
  }
}