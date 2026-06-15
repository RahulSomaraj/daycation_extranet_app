import 'package:extranet_app/app/theme/app_colors.dart';
import 'package:flutter/material.dart';

class QrCard extends StatelessWidget {
  const QrCard({
    super.key,
    required this.iconSize,
    this.iconWidth,
    this.iconHeight,
    required this.verticalPadding,
    required this.borderRadius,
  });

  final double iconSize;
  final double? iconWidth;
  final double? iconHeight;
  final double verticalPadding;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 411,
      padding: EdgeInsets.symmetric(vertical: verticalPadding),
      decoration: BoxDecoration(
        color: AppColors.qrCardBackground,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Center(
        child: SizedBox(
          width: iconWidth ?? iconSize,
          height: iconHeight ?? iconSize,
          child: Image.asset('assets/images/Vector.png', fit: BoxFit.contain),
        ),
      ),
    );
  }
}
