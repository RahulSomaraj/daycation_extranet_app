import 'package:extranet_app/features/QR_Scan/domain/entities/reservation.dart';
import 'package:meta/meta.dart';

@immutable
sealed class QrScanState {}

class QrScanIdle extends QrScanState {}

class QrScannerActive extends QrScanState {}

class QrScanLoading extends QrScanState {}

class QrScanSuccess extends QrScanState {
  QrScanSuccess(this.reservation);

  final Reservation reservation;
}

class QrScanFailure extends QrScanState {
  QrScanFailure(this.message);

  final String message;
}
