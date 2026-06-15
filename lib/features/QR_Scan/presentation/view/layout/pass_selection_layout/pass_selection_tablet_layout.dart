import 'package:extranet_app/app/theme/app_text_styles.dart';
import 'package:extranet_app/app/common/widgets/app_button.dart';
import 'package:extranet_app/app/theme/app_colors.dart';
import 'package:extranet_app/app/router/app_routes.dart';
import 'package:extranet_app/features/QR_Scan/domain/entities/reservation.dart';
import 'package:extranet_app/features/QR_Scan/domain/entities/resort_pass_inventory.dart';
import 'package:extranet_app/features/QR_Scan/presentation/bloc/bloc/pass_selection_bloc.dart';
import 'package:extranet_app/features/QR_Scan/presentation/bloc/bloc/pass_selection_event.dart';
import 'package:extranet_app/features/QR_Scan/presentation/bloc/bloc/pass_selection_state.dart';
import 'package:extranet_app/features/pass_allocation/presentation/view/widgets/allocation_seat_grid_card.dart';
import 'package:extranet_app/features/pass_allocation/presentation/view/widgets/seat_item.dart';
import 'package:extranet_app/features/QR_Scan/presentation/view/widgets/pass_ticket_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class PassSelectionTabletLayout extends StatelessWidget {
  const PassSelectionTabletLayout({
    super.key,
    required this.reservation,
  });

  final Reservation reservation;

  List<_PassGroup> _groupByPass(List<ReservationItem> items) {
    final map = <int, _PassGroup>{};
    for (final item in items) {
      final existing = map[item.passId];
      if (existing == null) {
        map[item.passId] = _PassGroup(
          passId: item.passId,
          passName: item.passName,
          adultCount: _isAdult(item.guestType) ? item.quantity : 0,
          childCount: _isChild(item.guestType) ? item.quantity : 0,
        );
      } else {
        map[item.passId] = existing.copyWith(
          adultCount:
              existing.adultCount + (_isAdult(item.guestType) ? item.quantity : 0),
          childCount:
              existing.childCount + (_isChild(item.guestType) ? item.quantity : 0),
        );
      }
    }
    return map.values.toList();
  }

  bool _isAdult(String guestType) => guestType.toUpperCase() == 'ADULT';
  bool _isChild(String guestType) => guestType.toUpperCase() == 'CHILD';

  @override
  Widget build(BuildContext context) {
    final groupedItems = _groupByPass(reservation.items);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: BlocConsumer<PassSelectionBloc, PassSelectionState>(
          listener: (context, state) {
            if (state.message != null && state.message!.isNotEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message!)),
              );
            }
            if (state.inventory != null) {
              context.go(
                AppRoutes.passAllocation,
                extra: {
                  'inventory': state.inventory,
                  'reservationDate': reservation.reservationDate,
                  'reservation': reservation,
                },
              );
            }
          },
          builder: (context, state) {
            final seats = _buildSeats(state.inventory);
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(30, 44, 30, 34),
                child: Column(
                  children: [
                const Text(
                  'Select a Pass for Check-In',
                  style: AppTextStyles.qrTitleTablet,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 44),
                Text(
                  reservation.confirmationNumber,
                  style: AppTextStyles.passcodeTextTablet,
                ),
                const Text(
                  'Confirmation number',
                  style: AppTextStyles.confirmationTitleTextTablet,
                ),
                const SizedBox(height: 44),
                ...groupedItems.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: PassTicketCard(
                      title: item.passName,
                      groupType: 'Adults ${item.adultCount} & Child',
                      totalPasses: item.totalPasses,
                      passSuffix: '${item.childCount}',
                      passCheckedIn:
                          reservation.isCheckedInForPass(item.passId),
                      selected: state.selectedPassId == item.passId,
                      onTap: () => context.read<PassSelectionBloc>().add(
                            PassCardSelected(item.passId),
                          ),
                      height: 128,
                      titleFontSize: 24,
                      groupFontSize: 19,
                      passSuffixFontSize: 34,
                      totalLabelFontSize: 18,
                      totalCountFontSize: 38,
                      innerHorizontalMargin: 52,
                      innerVerticalMargin: 6,
                      innerHorizontalPadding: 22,
                      innerVerticalPadding: 14,
                      ticketRadius: 16,
                      innerRadius: 11,
                      cutoutSize: 24,
                      cutoutTop: 39,
                      dottedLineLeftPadding: 30,
                      dottedLineRightPadding: 20,
                      dottedLineSegmentCount: 7,
                      dottedLineSegmentWidth: 1.31,
                      dottedLineSegmentHeight: 8,
                      innerRightMargin: 20,
                      totalCountFontOverride: 25,
                    ),
                  ),
                ),
                const SizedBox(height: 46),
                const Text(
                  'Select a Pass Type to Allocate Inventory',
                  style: AppTextStyles.qrInstructionTablet,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 80),
                AppButton(
                  label: state.loading ? 'LOADING...' : 'ALLOCATE PASS',
                  height: 70,
                  icon: Icons.arrow_circle_right_rounded,
                  iconSize: 30,
                  iconWidth: 30,
                  iconHeight: 30,
                  textStyle: AppTextStyles.buttonTextTablet,
                  borderRadius: 100,
                  backgroundColor: const Color(0xFF1AB8C9),
                  onPressed: state.loading
                      ? null
                      : () => context.read<PassSelectionBloc>().add(
                            const AllocatePassPressed(),
                          ),
                ),
                if (seats.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  AllocationSeatGridCard(seats: seats),
                ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  List<SeatItem> _buildSeats(ResortPassInventory? inventory) {
    if (inventory == null) return const <SeatItem>[];
    return inventory.items
        .map<SeatItem>((item) {
          final status = item.status.toUpperCase();
          final color = status == 'AVAILABLE'
              ? AppColors.passAllocationAvailable
              : AppColors.passAllocationUnavailable;
          return SeatItem(item.passCode, color);
        })
        .toList();
  }
}

class _PassGroup {
  const _PassGroup({
    required this.passId,
    required this.passName,
    required this.adultCount,
    required this.childCount,
  });

  final int passId;
  final String passName;
  final int adultCount;
  final int childCount;

  int get totalPasses => adultCount + childCount;

  _PassGroup copyWith({
    int? adultCount,
    int? childCount,
  }) {
    return _PassGroup(
      passId: passId,
      passName: passName,
      adultCount: adultCount ?? this.adultCount,
      childCount: childCount ?? this.childCount,
    );
  }
}
