import 'package:flutter/material.dart';

class ResponsiveHelper {
  // Screen size breakpoints (optimized for Web)
  static const double mobileMaxWidth = 600;
  static const double tabletMaxWidth = 1024;

  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < mobileMaxWidth;
  }

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= mobileMaxWidth && width < tabletMaxWidth;
  }

  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= tabletMaxWidth;
  }

  // Responsive width & height
  static double screenWidth(BuildContext context) => MediaQuery.of(context).size.width;
  static double screenHeight(BuildContext context) => MediaQuery.of(context).size.height;

  // Responsive padding
  static EdgeInsets responsivePadding(BuildContext context) {
    if (isMobile(context)) return const EdgeInsets.all(16);
    if (isTablet(context)) return const EdgeInsets.all(24);
    return const EdgeInsets.all(32);
  }

  // Responsive font size scaling
  static double fontSize(BuildContext context, double baseSize) {
    if (isMobile(context)) return baseSize * 0.9;
    if (isTablet(context)) return baseSize;
    return baseSize * 1.1;
  }

  // Responsive card / container width (for glass cards)
  static double cardWidth(BuildContext context) {
    final width = screenWidth(context);
    if (isMobile(context)) return width * 0.92;
    if (isTablet(context)) return width * 0.75;
    return 420; // Fixed max width for desktop login card (same as your desktop)
  }

  // Responsive max width for main content
  static double maxContentWidth(BuildContext context) {
    if (isMobile(context)) return screenWidth(context) * 0.95;
    return 1200;
  }

  // Responsive grid columns
  static int gridCrossAxisCount(BuildContext context) {
    if (isMobile(context)) return 2;
    if (isTablet(context)) return 3;
    return 4;
  }
}