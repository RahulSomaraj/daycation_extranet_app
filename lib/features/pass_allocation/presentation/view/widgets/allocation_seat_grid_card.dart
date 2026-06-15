import 'package:extranet_app/app/theme/app_colors.dart';
import 'package:extranet_app/app/theme/app_text_styles.dart';
import 'package:extranet_app/features/pass_allocation/presentation/view/widgets/legend_item.dart';
import 'package:extranet_app/features/pass_allocation/presentation/view/widgets/seat_item.dart';
import 'package:extranet_app/features/pass_allocation/presentation/view/widgets/seat_tile.dart';
import 'package:flutter/material.dart';

class AllocationSeatGridCard extends StatelessWidget {
  const AllocationSeatGridCard({
    super.key,
    required this.seats,
    this.onSeatTap,
    this.inHouseDaycationTextStyle,
    this.legendTextStyle,
    this.selectedSeatColor = AppColors.passAllocationSelected,
    this.selectedLegendLabel = 'Selected',
    this.seatSize = 68,
    this.seatRadius = 13,
    this.cardRadius = 28,
    this.gridCrossAxisSpacing = 8,
    this.gridMainAxisSpacing = 4,
    this.gridChildAspectRatio = 1,
    this.crossAxisCount = 4,
  });

  final List<SeatItem> seats;
  final ValueChanged<SeatItem>? onSeatTap;
  final TextStyle? inHouseDaycationTextStyle;
  final TextStyle? legendTextStyle;
  final Color selectedSeatColor;
  final String selectedLegendLabel;
  final double seatSize;
  final double seatRadius;
  final double cardRadius;
  final double gridCrossAxisSpacing;
  final double gridMainAxisSpacing;
  final double gridChildAspectRatio;
  final int crossAxisCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 16),
      decoration: BoxDecoration(
        color: AppColors.passAllocationCardBackground,
        borderRadius: BorderRadius.circular(cardRadius),
      ),
      child: Column(
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: seats.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: gridCrossAxisSpacing,
              mainAxisSpacing: gridMainAxisSpacing,
              childAspectRatio: gridChildAspectRatio,
            ),
            itemBuilder: (context, index) => SeatTile(
              seat: seats[index],
              size: seatSize,
              radius: seatRadius,
              selectedSeatColor: selectedSeatColor,
              onTap: onSeatTap == null ? null : () => onSeatTap!(seats[index]),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.business, size: 16, color: Color(0xFF7A7A82)),
              const SizedBox(width: 4),
              Text(
                'In-house',
                style:
                    inHouseDaycationTextStyle ??
                    AppTextStyles.confirmationTitleTextMobile.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(width: 28),
              const Icon(Icons.local_drink, size: 16, color: Color(0xFF7A7A82)),
              const SizedBox(width: 4),
              Text(
                'Daycation',
                style:
                    inHouseDaycationTextStyle ??
                    AppTextStyles.confirmationTitleTextMobile.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                LegendItem(
                  'Available',
                  AppColors.passAllocationAvailable,
                  textStyle: legendTextStyle,
                ),
                const SizedBox(width: 12),
                LegendItem(
                  selectedLegendLabel,
                  selectedSeatColor,
                  textStyle: legendTextStyle,
                ),
                const SizedBox(width: 12),
                LegendItem(
                  'Unavailable',
                  AppColors.passAllocationUnavailable,
                  textStyle: legendTextStyle,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
