import 'package:extranet_app/app/theme/app_colors.dart';
import 'package:flutter/material.dart';

class PassTicketDottedDivider extends StatelessWidget {
  const PassTicketDottedDivider({
    super.key,
    required this.leftPadding,
    required this.rightPadding,
    required this.segmentCount,
    required this.segmentWidth,
    required this.segmentHeight,
    this.topPadding = 10,
    this.bottomPadding = 10,
  });

  final double leftPadding;
  final double rightPadding;
  final int segmentCount;
  final double segmentWidth;
  final double segmentHeight;
  final double topPadding;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: leftPadding,
        right: rightPadding,
        top: topPadding,
        bottom: bottomPadding,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(
          segmentCount,
          (_) => Container(
            width: segmentWidth,
            height: segmentHeight,
            decoration: BoxDecoration(
              color: const Color(0xFF0F1316).withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }
}

class PassTicketCutout extends StatelessWidget {
  const PassTicketCutout({
    super.key,
    required this.alignmentLeft,
    required this.offset,
    required this.top,
    required this.size,
  });

  final bool alignmentLeft;
  final double offset;
  final double top;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: alignmentLeft ? offset : null,
      right: alignmentLeft ? null : offset,
      top: top,
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: AppColors.pageBackground,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
