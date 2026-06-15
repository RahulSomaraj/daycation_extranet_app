import 'package:extranet_app/app/theme/app_colors.dart';
import 'package:extranet_app/features/pass_allocation/presentation/view/widgets/seat_item.dart';
import 'package:flutter/material.dart';

class SeatTile extends StatelessWidget {
  const SeatTile({
    super.key,
    required this.seat,
    required this.size,
    required this.radius,
    this.selectedSeatColor = AppColors.passAllocationSelected,
    this.onTap,
  });

  final SeatItem seat;
  final double size;
  final double radius;
  final Color selectedSeatColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: size,
        height: size,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              color: seat.color,
              borderRadius: BorderRadius.circular(radius),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  seat.label,
                  style: TextStyle(
                    color: seat.color == selectedSeatColor
                        ? AppColors.white
                        : const Color(0xFF2A2A32),
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                if (seat.icon != null) ...[
                  const SizedBox(height: 2),
                  Icon(seat.icon, size: 15, color: const Color(0xFF6A6A78)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
