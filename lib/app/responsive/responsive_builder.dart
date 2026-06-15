import 'package:flutter/widgets.dart';

import 'breakpoints.dart';
import 'device_type.dart';

typedef ResponsiveWidgetBuilder =
    Widget Function(BuildContext context, DeviceType deviceType);

class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({super.key, required this.builder});

  final ResponsiveWidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    final deviceType = _resolveDeviceType(context);
    return builder(context, deviceType);
  }

  DeviceType _resolveDeviceType(BuildContext context) {
    if (AppBreakpoints.isMobile(context)) {
      return DeviceType.mobile;
    }
    return DeviceType.tablet;
  }
}
