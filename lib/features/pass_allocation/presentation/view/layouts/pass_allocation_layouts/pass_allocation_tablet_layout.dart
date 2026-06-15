import 'package:extranet_app/app/common/widgets/app_button.dart';
import 'package:extranet_app/app/di/app_dependencies.dart';
import 'package:extranet_app/app/router/app_routes.dart';
import 'package:extranet_app/app/theme/app_colors.dart';
import 'package:extranet_app/app/theme/app_text_styles.dart';
import 'package:extranet_app/core/auth/app_logout.dart';
import 'package:extranet_app/features/QR_Scan/domain/entities/reservation.dart';
import 'package:extranet_app/features/QR_Scan/domain/entities/resort_pass_inventory.dart';
import 'package:extranet_app/features/QR_Scan/domain/failures/reservation_failure.dart';
import 'package:extranet_app/features/QR_Scan/presentation/view/widgets/pass_ticket_card.dart';
import 'package:extranet_app/features/pass_allocation/domain/repo/pass_allocation_repository.dart';
import 'package:extranet_app/features/pass_allocation/presentation/bloc/bloc/pass_allocation_bloc.dart';
import 'package:extranet_app/features/pass_allocation/presentation/bloc/bloc/pass_allocation_event.dart';
import 'package:extranet_app/features/pass_allocation/presentation/bloc/bloc/pass_allocation_state.dart';
import 'package:extranet_app/features/pass_allocation/presentation/view/widgets/allocation_seat_grid_card.dart';
import 'package:extranet_app/features/pass_allocation/presentation/view/widgets/info_chip.dart';
import 'package:extranet_app/features/pass_allocation/presentation/view/widgets/seat_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class PassAllocationTabletLayout extends StatefulWidget {
  const PassAllocationTabletLayout({
    super.key,
    this.inventory,
    this.reservationDate,
    this.reservation,
  });

  final ResortPassInventory? inventory;
  final String? reservationDate;
  final Reservation? reservation;

  @override
  State<PassAllocationTabletLayout> createState() =>
      _PassAllocationTabletLayoutState();
}

class _PassAllocationTabletLayoutState
    extends State<PassAllocationTabletLayout> {
  static const _allocatedColor = Color(0xFFB4542A);
  static const _monthNames = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  ResortPassInventory? _inventory;
  int? _selectedPassId;
  bool _isInventoryLoading = false;
  bool _isCheckedInMode = false;
  final Map<int, Set<int>> _selectedSeatIdsByPass = <int, Set<int>>{};
  final Map<int, Map<int, String>> _selectedSeatLabelsByPass =
      <int, Map<int, String>>{};
  final Set<int> _checkedInPassIdsLocal = <int>{};
  Set<int> _pendingCheckInPassIds = <int>{};

  @override
  void initState() {
    super.initState();
    _inventory = widget.inventory;
    _initializeSelection();
  }

  @override
  void didUpdateWidget(covariant PassAllocationTabletLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.inventory != widget.inventory) {
      _inventory = widget.inventory;
    }
    if (oldWidget.reservation != widget.reservation &&
        _selectedPassId == null) {
      _initializeSelection();
    }
  }

  List<SeatItem> _buildSeatsFromInventory() {
    final inventory = _inventory;
    if (inventory == null) return const <SeatItem>[];
    if (inventory.items.isNotEmpty) {
      return inventory.items.map((item) {
        final status = item.status.toUpperCase();
        final color = status == 'AVAILABLE'
            ? AppColors.passAllocationAvailable
            : AppColors.passAllocationUnavailable;
        return SeatItem(item.passCode, color, id: item.id);
      }).toList();
    }
    return List<SeatItem>.generate(
      inventory.count,
      (index) => SeatItem('P${index + 1}', AppColors.passAllocationAvailable),
    );
  }

  List<_PassGroup> _groupByPass(List<ReservationItem> items) {
    final map = <int, _PassGroup>{};
    for (final item in items) {
      final existing = map[item.passId];
      if (existing == null) {
        map[item.passId] = _PassGroup(
          passId: item.passId,
          passName: item.passName,
          passThumbnail: item.passThumbnail,
          adultCount: _isAdult(item.guestType) ? item.quantity : 0,
          childCount: _isChild(item.guestType) ? item.quantity : 0,
        );
      } else {
        map[item.passId] = existing.copyWith(
          adultCount:
              existing.adultCount +
              (_isAdult(item.guestType) ? item.quantity : 0),
          childCount:
              existing.childCount +
              (_isChild(item.guestType) ? item.quantity : 0),
        );
      }
    }
    return map.values.toList();
  }

  bool _isAdult(String guestType) => guestType.toUpperCase() == 'ADULT';
  bool _isChild(String guestType) => guestType.toUpperCase() == 'CHILD';

  String _formatReservationDate(String? rawDate) {
    if (rawDate == null || rawDate.trim().isEmpty) return '--';
    final parsedDate = DateTime.tryParse(rawDate.trim());
    if (parsedDate == null) return '--';
    final month = _monthNames[parsedDate.month - 1];
    final day = parsedDate.day.toString().padLeft(2, '0');
    return '$month,$day,${parsedDate.year}';
  }

  List<String> _sortedSeatLabels(Set<String> labels) {
    final sorted = labels.toList()
      ..sort((a, b) {
        final regExp = RegExp(r'^([A-Za-z]+)(\d+)$');
        final aMatch = regExp.firstMatch(a);
        final bMatch = regExp.firstMatch(b);
        if (aMatch != null && bMatch != null) {
          final letterCompare = aMatch.group(1)!.compareTo(bMatch.group(1)!);
          if (letterCompare != 0) return letterCompare;
          return int.parse(
            aMatch.group(2)!,
          ).compareTo(int.parse(bMatch.group(2)!));
        }
        return a.compareTo(b);
      });
    return sorted;
  }

  bool _isAllocatedInventory(ResortPassInventory? inventory) {
    if (inventory == null) return false;
    return inventory.items.any(
      (item) => item.status.toUpperCase() == 'ALLOCATED',
    );
  }

  bool _isPassCheckedIn(int passId) {
    return (widget.reservation?.isCheckedInForPass(passId) ?? false) ||
        _checkedInPassIdsLocal.contains(passId);
  }

  void _initializeSelection() {
    final groupedItems = _groupByPass(widget.reservation?.items ?? const []);
    if (groupedItems.isEmpty) return;
    final firstPassId = groupedItems.first.passId;
    _selectedPassId = firstPassId;
    if (_inventory == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _onPassSelected(firstPassId);
        }
      });
    }
  }

  Future<void> _onPassSelected(int passId) async {
    setState(() {
      _selectedPassId = passId;
      _isInventoryLoading = true;
    });

    try {
      final inventory = await AppDependencies.getResortPassesUseCase(passId);
      if (!mounted) return;
      setState(() {
        _inventory = inventory;
        _isInventoryLoading = false;
        _isCheckedInMode =
            _isAllocatedInventory(inventory) || _isPassCheckedIn(passId);
      });
    } on ReservationFailure catch (e) {
      if (!mounted) return;
      setState(() => _isInventoryLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (!mounted) return;
      setState(() => _isInventoryLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load pass inventory: $e')),
      );
    }
  }

  void _submitCheckIn() {
    final reservationId = widget.reservation?.id;
    if (reservationId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Reservation id not found')));
      return;
    }

    final passes = _selectedSeatIdsByPass.entries
        .where((entry) => entry.value.isNotEmpty)
        .map(
          (entry) => CheckInPassSelection(
            passId: entry.key,
            passInstanceIds: entry.value.toList()..sort(),
          ),
        )
        .toList();

    if (passes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one seat to check in')),
      );
      return;
    }
    _pendingCheckInPassIds = passes.map((e) => e.passId).toSet();

    context.read<PassAllocationBloc>().add(
      PassAllocationCheckInSubmitted(
        reservationId: reservationId,
        passes: passes,
      ),
    );
  }

  void _submitCheckout() {
    final reservationId = widget.reservation?.id;
    final reservation = widget.reservation;
    if (reservationId == null || reservation == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Reservation id not found')));
      return;
    }

    final passes = reservation.passes
        .where((pass) => pass.passInstanceIds.isNotEmpty)
        .map(
          (pass) => CheckInPassSelection(
            passId: pass.passId,
            passInstanceIds: pass.passInstanceIds.toList()..sort(),
          ),
        )
        .toList();

    if (passes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No allocated passes to check out')),
      );
      return;
    }

    context.read<PassAllocationBloc>().add(
      PassAllocationCheckoutSubmitted(
        reservationId: reservationId,
        passes: passes,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedColor = _isCheckedInMode
        ? _allocatedColor
        : AppColors.passAllocationSelected;
    final isSubmitting =
        context.watch<PassAllocationBloc>().state is PassAllocationSubmitting;
    final currentPassId = _selectedPassId;
    final baseSeats = _buildSeatsFromInventory();
    final selectedSeatIds = currentPassId == null
        ? <int>{}
        : (_selectedSeatIdsByPass[currentPassId] ?? <int>{});
    final availableSeatLabels = baseSeats
        .where((seat) => seat.color == AppColors.passAllocationAvailable)
        .map((seat) => seat.label)
        .toSet();
    final availableSeatById = {
      for (final seat in baseSeats)
        if (seat.id != null && seat.color == AppColors.passAllocationAvailable)
          seat.id!: seat.label,
    };
    final seats = baseSeats
        .map(
          (seat) => selectedSeatIds.contains(seat.id)
              ? SeatItem(
                  seat.label,
                  selectedColor,
                  id: seat.id,
                  icon: seat.icon,
                )
              : seat,
        )
        .toList();
    final groupedItems = _groupByPass(widget.reservation?.items ?? const []);
    final isCurrentPassCheckedIn = currentPassId != null
        ? _isPassCheckedIn(currentPassId)
        : false;
    final availableSeatCount =
        availableSeatLabels.length - selectedSeatIds.length;
    final confirmationNumber =
        widget.reservation?.confirmationNumber.trim().isNotEmpty == true
        ? widget.reservation!.confirmationNumber
        : '--';
    final reservationDate = _formatReservationDate(widget.reservationDate);
    final allocatedFromApi = currentPassId == null
        ? const <String>[]
        : (widget.reservation?.allocatedPassCodesForPass(currentPassId) ??
              const <String>[]);
    final selectedForCurrentPass = currentPassId == null
        ? const <String>[]
        : ((_selectedSeatLabelsByPass[currentPassId] ?? const <int, String>{})
              .values
              .toList());
    final allAllocatedLabels = <String>{
      ...allocatedFromApi,
      ...selectedForCurrentPass,
    };
    final passesAllocatedText = allAllocatedLabels.isEmpty
        ? ''
        : _sortedSeatLabels(allAllocatedLabels).join(', ');

    return BlocListener<PassAllocationBloc, PassAllocationState>(
      listener: (context, state) {
        if (state is PassAllocationSubmitSuccess &&
            _pendingCheckInPassIds.isNotEmpty) {
          setState(() {
            _checkedInPassIdsLocal.addAll(_pendingCheckInPassIds);
            if (currentPassId != null &&
                _pendingCheckInPassIds.contains(currentPassId)) {
              _isCheckedInMode = true;
            }
            _pendingCheckInPassIds = <int>{};
          });
        } else if (state is PassAllocationSubmitFailure) {
          _pendingCheckInPassIds = <int>{};
        }
      },
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(30, 28, 30, 0),
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: IconButton(
                              onPressed: () {
                                if (context.canPop()) {
                                  context.pop();
                                } else {
                                  context.go(AppRoutes.qrScan);
                                }
                              },
                              icon: const Icon(
                                Icons.arrow_back,
                                size: 28,
                                color: AppColors.titleText,
                              ),
                            ),
                          ),
                          Center(
                            child: Column(
                              children: [
                                Text(
                                  confirmationNumber,
                                  style: AppTextStyles.passcodeTextTablet,
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Confirmation number',
                                  style:
                                      AppTextStyles.confirmationTitleTextTablet,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (groupedItems.isNotEmpty)
                        ...groupedItems.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 18),
                            child: PassTicketCard(
                              title: item.passName,
                              groupType:
                                  'Adults ${item.adultCount} & Child ${item.childCount}',
                              titleFontSize: 28,
                              groupFontSize: 18,
                              totalPasses: item.totalPasses,
                              passSuffix: '${item.childCount}',
                              passThumbnailUrl: item.passThumbnail,
                              passCheckedIn: _isPassCheckedIn(item.passId),
                              checkedInBadgeFontSize: 15,
                              checkedInBadgeHorizontalPadding: 12,
                              checkedInBadgeVerticalPadding: 8,
                              thumbnailWidthFactor: 0.99,
                              selected: _selectedPassId == item.passId,
                              onTap: () => _onPassSelected(item.passId),
                              height: 128,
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
                        )
                      else
                        PassTicketCard(
                          title: 'Pool Day Pass',
                          groupType: 'Available',
                          titleFontSize: 25,
                          groupFontSize: 15,
                          totalPasses: seats.length,
                          passSuffix: 'Seats',
                          selected: false,
                          height: 128,
                          thumbnailWidthFactor: 0.98,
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
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          InfoChip(
                            label: reservationDate,
                            icon: Icons.calendar_today_outlined,
                            textStyle: AppTextStyles.confirmationTitleTextTablet
                                .copyWith(
                                  color: AppColors.passAllocationChipForeground,
                                ),
                            iconSize: 16,
                            horizontalPadding: 14,
                            verticalPadding: 8,
                          ),
                          const Spacer(),
                          InfoChip(
                            label: '$availableSeatCount Seats left',
                            iconAssetPath: 'assets/images/Vector (1).png',
                            textStyle: AppTextStyles.confirmationTitleTextTablet
                                .copyWith(
                                  color: AppColors.passAllocationChipForeground,
                                ),
                            iconSize: 16,
                            horizontalPadding: 14,
                            verticalPadding: 8,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Passes allocated: $passesAllocatedText',
                        style: AppTextStyles.confirmationTitleTextMobile
                            .copyWith(
                              fontSize: 24,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF2D2D2D),
                            ),
                      ),
                      const SizedBox(height: 20),
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: _isInventoryLoading
                              ? const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 24),
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                )
                              : AllocationSeatGridCard(
                                  seats: seats,
                                  crossAxisCount: 6,
                                  gridMainAxisSpacing: 2,
                                  onSeatTap: (seat) {
                                    if (isCurrentPassCheckedIn) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text('Checked-In already'),
                                        ),
                                      );
                                      return;
                                    }

                                    final isSelectable =
                                        availableSeatLabels.contains(
                                          seat.label,
                                        ) ||
                                        selectedSeatIds.contains(seat.id);
                                    if (!isSelectable) return;
                                    if (currentPassId == null ||
                                        seat.id == null) {
                                      return;
                                    }
                                    setState(() {
                                      final passSelectedIds =
                                          _selectedSeatIdsByPass.putIfAbsent(
                                            currentPassId,
                                            () => <int>{},
                                          );
                                      final passSelectedLabels =
                                          _selectedSeatLabelsByPass.putIfAbsent(
                                            currentPassId,
                                            () => <int, String>{},
                                          );
                                      if (passSelectedIds.contains(seat.id)) {
                                        passSelectedIds.remove(seat.id);
                                        passSelectedLabels.remove(seat.id);
                                      } else {
                                        final label =
                                            availableSeatById[seat.id!] ??
                                            seat.label;
                                        passSelectedIds.add(seat.id!);
                                        passSelectedLabels[seat.id!] = label;
                                      }
                                    });
                                  },
                                  selectedSeatColor: selectedColor,
                                  selectedLegendLabel: _isCheckedInMode
                                      ? 'Allocated'
                                      : 'Selected',
                                  inHouseDaycationTextStyle: AppTextStyles
                                      .confirmationTitleTextTablet
                                      .copyWith(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16,
                                      ),
                                  legendTextStyle: AppTextStyles
                                      .confirmationTitleTextTablet
                                      .copyWith(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16,
                                      ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(30, 50, 30, 0),
                child: Column(
                  // mainAxisSize: MainAxisSize.min,
                  children: [
                    AppButton(
                      label: _isCheckedInMode
                          ? 'CHECK-OUT'
                          : (isSubmitting ? 'CHECKING IN...' : 'CHECK-IN'),
                      height: 70,
                      icon: Icons.verified_rounded,
                      textStyle: AppTextStyles.buttonTextTablet.copyWith(
                        fontSize: 24,
                      ),
                      borderRadius: 100,
                      backgroundColor: AppColors.primaryButton,
                      iconSize: 30,
                      onPressed: _isCheckedInMode
                          ? (isSubmitting ? null : _submitCheckout)
                          : (isSubmitting ? null : _submitCheckIn),
                    ),
                    // const SizedBox(height: 20),
                    TextButton(
                      onPressed: () => performAppLogout(context),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.titleText,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Logout',
                        style: AppTextStyles.confirmationTitleTextTablet
                            .copyWith(
                              fontSize: 28,
                              fontWeight: FontWeight.w500,
                              color: AppColors.titleText,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.titleText,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PassGroup {
  const _PassGroup({
    required this.passId,
    required this.passName,
    this.passThumbnail,
    required this.adultCount,
    required this.childCount,
  });

  final int passId;
  final String passName;
  final String? passThumbnail;
  final int adultCount;
  final int childCount;

  int get totalPasses => adultCount + childCount;

  _PassGroup copyWith({
    String? passThumbnail,
    int? adultCount,
    int? childCount,
  }) {
    return _PassGroup(
      passId: passId,
      passName: passName,
      passThumbnail: passThumbnail ?? this.passThumbnail,
      adultCount: adultCount ?? this.adultCount,
      childCount: childCount ?? this.childCount,
    );
  }
}
