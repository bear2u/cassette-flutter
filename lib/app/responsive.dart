import 'package:flutter/material.dart';

enum DeviceScreenType {
  compact, // Phone (< 600)
  medium,  // Tablet Portrait (600 - 899)
  large,   // Tablet Landscape / Large Screen (>= 900)
}

class ResponsiveLayout extends StatelessWidget {
  final Widget Function(BuildContext context, BoxConstraints constraints, DeviceScreenType screenType) builder;

  const ResponsiveLayout({
    super.key,
    required this.builder,
  });

  static DeviceScreenType getScreenType(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 900) {
      return DeviceScreenType.large;
    } else if (width >= 600) {
      return DeviceScreenType.medium;
    } else {
      return DeviceScreenType.compact;
    }
  }

  static bool isTabletLandscape(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return size.width >= 900 && size.width > size.height;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        DeviceScreenType screenType;
        if (constraints.maxWidth >= 900) {
          screenType = DeviceScreenType.large;
        } else if (constraints.maxWidth >= 600) {
          screenType = DeviceScreenType.medium;
        } else {
          screenType = DeviceScreenType.compact;
        }
        return builder(context, constraints, screenType);
      },
    );
  }
}
