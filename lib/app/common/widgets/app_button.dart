import 'package:extranet_app/app/theme/app_colors.dart';
import 'package:flutter/material.dart';

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.height,
    this.onPressed,
    this.icon,
    this.iconSize = 24,
    this.iconWidth,
    this.iconHeight,
    required this.textStyle,
    this.borderRadius = 12,
    this.backgroundColor = AppColors.primaryButton,
    this.foregroundColor = AppColors.white,
  });

  final String label;
  final double height;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double iconSize;
  final double? iconWidth;
  final double? iconHeight;
  final TextStyle textStyle;
  final double borderRadius;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final buttonChild = Text(label, style: textStyle);

    return SizedBox(
      width: double.infinity,
      height: height,
      child: icon == null
          ? ElevatedButton(
              onPressed: onPressed ?? () {},
              style: _buttonStyle(),
              child: buttonChild,
            )
          : ElevatedButton.icon(
              onPressed: onPressed ?? () {},
              icon: SizedBox(
                width: iconWidth ?? iconSize,
                height: iconHeight ?? iconSize,
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: Icon(icon, size: iconSize),
                ),
              ),
              label: buttonChild,
              style: _buttonStyle(),
            ),
    );
  }

  ButtonStyle _buttonStyle() {
    return ElevatedButton.styleFrom(
      foregroundColor: foregroundColor,
      backgroundColor: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      elevation: 0,
    );
  }
}
