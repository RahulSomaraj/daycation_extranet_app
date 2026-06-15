import 'package:extranet_app/app/responsive/device_type.dart';
import 'package:extranet_app/app/responsive/responsive_builder.dart';
import 'package:extranet_app/app/router/app_routes.dart';
import 'package:extranet_app/app/theme/app_colors.dart';
import 'package:extranet_app/app/di/app_dependencies.dart';
import 'package:extranet_app/features/QR_Scan/domain/entities/reservation.dart';
import 'package:extranet_app/features/QR_Scan/domain/entities/resort_pass_inventory.dart';
import 'package:extranet_app/features/pass_allocation/presentation/bloc/bloc/pass_allocation_bloc.dart';
import 'package:extranet_app/features/pass_allocation/presentation/bloc/bloc/pass_allocation_state.dart';
import 'package:extranet_app/features/pass_allocation/presentation/view/layouts/pass_allocation_layouts/pass_allocation_mobile_layout.dart';
import 'package:extranet_app/features/pass_allocation/presentation/view/layouts/pass_allocation_layouts/pass_allocation_tablet_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class PassAllocationPage extends StatelessWidget {
  const PassAllocationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final extra = GoRouterState.of(context).extra;
    ResortPassInventory? inventory;
    String? reservationDate;
    Reservation? reservation;

    if (extra is ResortPassInventory?) {
      inventory = extra;
    } else if (extra is Map<String, dynamic>) {
      inventory = extra['inventory'] as ResortPassInventory?;
      reservationDate = extra['reservationDate'] as String?;
      reservation = extra['reservation'] as Reservation?;
      if (reservationDate == null || reservationDate.trim().isEmpty) {
        reservationDate = reservation?.reservationDate;
      }
    }

    return BlocProvider(
      create: (_) => PassAllocationBloc(
        checkInReservation: AppDependencies.checkInReservationUseCase,
        checkoutReservation: AppDependencies.checkoutReservationUseCase,
      ),
      child: BlocListener<PassAllocationBloc, PassAllocationState>(
        listener: (context, state) {
          if (state is PassAllocationCheckoutSuccess) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
            context.go(AppRoutes.qrScan);
          } else if (state is PassAllocationSubmitSuccess) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          } else if (state is PassAllocationSubmitFailure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.pageBackground,
          body: SafeArea(
            child: ResponsiveBuilder(
              builder: (context, deviceType) {
                if (deviceType == DeviceType.mobile) {
                  return PassAllocationMobileLayout(
                    inventory: inventory,
                    reservationDate: reservationDate,
                    reservation: reservation,
                  );
                }
                return PassAllocationTabletLayout(
                  inventory: inventory,
                  reservationDate: reservationDate,
                  reservation: reservation,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
