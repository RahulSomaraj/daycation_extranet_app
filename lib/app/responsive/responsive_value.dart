import 'package:flutter/widgets.dart';

import 'breakpoints.dart';

class ResponsiveValue<T> {
  const ResponsiveValue({required this.mobile, this.tablet});

  final T mobile;
  final T? tablet;

  T resolve(BuildContext context) {
    if (AppBreakpoints.isTablet(context)) {
      return tablet ?? mobile;
    }
    return mobile;
  }
}
