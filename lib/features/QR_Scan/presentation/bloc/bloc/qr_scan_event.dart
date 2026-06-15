import 'package:meta/meta.dart';

@immutable
sealed class QrScanEvent {
  const QrScanEvent();
}

class QrScanStarted extends QrScanEvent {
  const QrScanStarted();
}

class QrCodeDetected extends QrScanEvent {
  const QrCodeDetected({required this.rawValue});

  final String rawValue;
}
