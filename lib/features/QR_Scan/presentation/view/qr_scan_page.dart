import 'package:flutter/material.dart';
import 'package:extranet_app/app/theme/app_colors.dart';
import 'package:extranet_app/app/di/app_dependencies.dart';
import 'package:extranet_app/app/responsive/device_type.dart';
import 'package:extranet_app/app/responsive/responsive_builder.dart';
import 'package:extranet_app/features/QR_Scan/presentation/bloc/bloc/qr_scan_bloc.dart';
import 'package:extranet_app/features/QR_Scan/presentation/view/layout/qr_scan_layout/qr_scan_mobile_layout.dart';
import 'package:extranet_app/features/QR_Scan/presentation/view/layout/qr_scan_layout/qr_scan_tablet_layout.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class QrScanPage extends StatelessWidget {
  const QrScanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => QrScanBloc(
        getReservation: AppDependencies.getReservationByConfirmationUseCase,
      ),
      child: Scaffold(
        backgroundColor: AppColors.pageBackground,
        body: SafeArea(
          child: ResponsiveBuilder(
            builder: (context, deviceType) {
              if (deviceType == DeviceType.mobile) {
                return const QrScanMobileLayout();
              }
              return const QrScanTabletLayout();
            },
          ),
        ),
      ),
    );
  }
}
