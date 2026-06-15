import 'package:extranet_app/app/common/widgets/app_button.dart';
import 'package:extranet_app/app/router/app_routes.dart';
import 'package:extranet_app/app/theme/app_text_styles.dart';
import 'package:extranet_app/features/QR_Scan/presentation/bloc/bloc/qr_scan_bloc.dart';
import 'package:extranet_app/features/QR_Scan/presentation/bloc/bloc/qr_scan_event.dart';
import 'package:extranet_app/features/QR_Scan/presentation/bloc/bloc/qr_scan_state.dart';
import 'package:extranet_app/features/QR_Scan/presentation/view/widgets/qr_card_widget.dart';
import 'package:extranet_app/features/QR_Scan/presentation/view/widgets/qr_scan_camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class QrScanTabletLayout extends StatelessWidget {
  const QrScanTabletLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 40, 28, 30),
          child: BlocConsumer<QrScanBloc, QrScanState>(
            listenWhen: (previous, current) =>
                current is QrScanSuccess || current is QrScanFailure,
            listener: (context, state) {
              if (state is QrScanSuccess) {
                context.go(
                  AppRoutes.passAllocation,
                  extra: {
                    'reservationDate': state.reservation.reservationDate,
                    'reservation': state.reservation,
                  },
                );
              } else if (state is QrScanFailure) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(state.message)));
              }
            },
            builder: (context, state) {
              final showPlaceholder = state is QrScanIdle;
              final isLoading = state is QrScanLoading;
              return Column(
                children: [
                  const Text(
                    'Scan QR Code for Check-In',
                    style: AppTextStyles.qrTitleTablet,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 50),
                  SizedBox(
                    height: 411,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        QrScanCamera(
                          isRunning: !showPlaceholder,
                          borderRadius: 44,
                          onQrValue: (rawValue) => context
                              .read<QrScanBloc>()
                              .add(QrCodeDetected(rawValue: rawValue)),
                        ),
                        if (showPlaceholder)
                          const QrCard(
                            iconSize: 220,
                            verticalPadding: 76,
                            borderRadius: 44,
                            iconWidth: 215,
                            iconHeight: 192,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 45),
                  const Text(
                    'Align the QR code within the frame to scan.',
                    style: AppTextStyles.qrInstructionTablet,
                    textAlign: TextAlign.center,
                  ),
                  const Spacer(),
                  AppButton(
                    label: isLoading ? 'SCANNING...' : 'SCAN PASS',
                    height: 70,
                    icon: Icons.qr_code_scanner_rounded,
                    iconSize: 30,
                    iconWidth: 30,
                    iconHeight: 24,
                    textStyle: AppTextStyles.buttonTextTablet,
                    borderRadius: 100,
                    onPressed: isLoading
                        ? null
                        : () => context.read<QrScanBloc>().add(
                            const QrScanStarted(),
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
