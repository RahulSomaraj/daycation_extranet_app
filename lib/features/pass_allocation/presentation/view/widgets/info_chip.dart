import 'package:extranet_app/app/theme/app_colors.dart';
import 'package:flutter/material.dart';

class InfoChip extends StatelessWidget {
  const InfoChip({
    super.key,
    required this.label,
    this.icon,
    this.iconAssetPath,
    this.textStyle = const TextStyle(
      color: AppColors.passAllocationChipForeground,
      fontWeight: FontWeight.w700,
      fontSize: 12,
    ),
    this.iconSize = 14,
    this.horizontalPadding = 10,
    this.verticalPadding = 6,
  });

  final String label;
  final IconData? icon;
  final String? iconAssetPath;
  final TextStyle textStyle;
  final double iconSize;
  final double horizontalPadding;
  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      decoration: BoxDecoration(
        color: AppColors.passAllocationChipBackground,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          if (iconAssetPath != null && iconAssetPath!.isNotEmpty)
            Image.asset(
              iconAssetPath!,
              width: iconSize,
              height: iconSize,
              fit: BoxFit.contain,
            )
          else if (icon != null)
            Icon(
              icon,
              size: iconSize,
              color: AppColors.passAllocationChipForeground,
            ),
          const SizedBox(width: 6),
          Text(label, style: textStyle),
        ],
      ),
    );
  }
}
