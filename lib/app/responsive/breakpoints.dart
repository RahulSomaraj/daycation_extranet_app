import 'package:flutter/widgets.dart';

class AppBreakpoints {
  static const double mobileMax = 599;

  static bool isMobile(BuildContext context) {
    return MediaQuery.sizeOf(context).width <= mobileMax;
  }

  static bool isTablet(BuildContext context) {
    return MediaQuery.sizeOf(context).width > mobileMax;
  }
}
