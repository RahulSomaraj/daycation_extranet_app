import 'package:extranet_app/app/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class LegendItem extends StatelessWidget {
  const LegendItem(
    this.label,
    this.color, {
    super.key,
    this.textStyle,
    this.boxSize = 20,
    this.boxRadius = 6,
    this.gap = 5,
  });

  final String label;
  final Color color;
  final TextStyle? textStyle;
  final double boxSize;
  final double boxRadius;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: boxSize,
          height: boxSize,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(boxRadius),
          ),
        ),
        SizedBox(width: gap),
        Text(
          label,
          style: textStyle ??
              AppTextStyles.confirmationTitleTextMobile.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
        ),
      ],
    );
  }
}
