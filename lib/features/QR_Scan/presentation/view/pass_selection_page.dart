import 'package:extranet_app/app/theme/app_colors.dart';
import 'package:extranet_app/app/responsive/device_type.dart';
import 'package:extranet_app/app/responsive/responsive_builder.dart';
import 'package:extranet_app/app/di/app_dependencies.dart';
import 'package:extranet_app/features/QR_Scan/domain/entities/reservation.dart';
import 'package:extranet_app/features/QR_Scan/presentation/bloc/bloc/pass_selection_bloc.dart';
import 'package:extranet_app/features/QR_Scan/presentation/view/layout/pass_selection_layout/pass_selection_mobile_layout.dart';
import 'package:extranet_app/features/QR_Scan/presentation/view/layout/pass_selection_layout/pass_selection_tablet_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class PassSelectionPage extends StatelessWidget {
  const PassSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final reservation = GoRouterState.of(context).extra as Reservation?;

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      body: SafeArea(
        child: ResponsiveBuilder(
          builder: (context, deviceType) {
            if (reservation == null) {
              return const Center(
                child: Text('No reservation data found. Please scan again.'),
              );
            }
            return BlocProvider(
              create: (_) => PassSelectionBloc(
                getResortPasses: AppDependencies.getResortPassesUseCase,
              ),
              child: deviceType == DeviceType.mobile
                  ? PassSelectionMobileLayout(reservation: reservation)
                  : PassSelectionTabletLayout(reservation: reservation),
            );
          },
        ),
      ),
    );
  }
}
