import 'dart:async';

import 'package:extranet_app/app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Camera preview that stays mounted so [MobileScannerController] can attach once.
/// Pass [isRunning] false on idle to stop the camera without disposing the scanner.
class QrScanCamera extends StatefulWidget {
  const QrScanCamera({
    super.key,
    required this.isRunning,
    required this.borderRadius,
    required this.onQrValue,
  });

  final bool isRunning;
  final double borderRadius;
  final void Function(String rawValue) onQrValue;

  @override
  State<QrScanCamera> createState() => _QrScanCameraState();
}

class _QrScanCameraState extends State<QrScanCamera> {
  late final MobileScannerController _controller = MobileScannerController(
    autoStart: false,
    detectionSpeed: DetectionSpeed.unrestricted,
  );

  StreamSubscription<BarcodeCapture>? _barcodesSubscription;

  @override
  void initState() {
    super.initState();
    _barcodesSubscription = _controller.barcodes.listen(
      _onBarcode,
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('QrScanCamera barcodes error: $error');
      },
    );
    if (widget.isRunning) {
      _scheduleStart();
    }
  }

  @override
  void didUpdateWidget(QrScanCamera oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRunning && !oldWidget.isRunning) {
      _scheduleStart();
    } else if (!widget.isRunning && oldWidget.isRunning) {
      unawaited(_stop());
    }
  }

  void _scheduleStart() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.isRunning) return;
      unawaited(_start());
    });
  }

  Future<void> _start() async {
    try {
      if (!_controller.value.isRunning) {
        await _controller.start();
      }
    } on MobileScannerException catch (e) {
      debugPrint('QrScanCamera start failed: ${e.errorDetails?.message}');
    } catch (e, stackTrace) {
      debugPrint('QrScanCamera start failed: $e\n$stackTrace');
    }
  }

  Future<void> _stop() async {
    try {
      if (_controller.value.isRunning) {
        await _controller.stop();
      }
    } catch (e) {
      debugPrint('QrScanCamera stop failed: $e');
    }
  }

  void _onBarcode(BarcodeCapture capture) {
    if (!widget.isRunning) return;

    for (final barcode in capture.barcodes) {
      final value = _readBarcodeValue(barcode);
      if (value == null || value.isEmpty) continue;
      widget.onQrValue(value);
      return;
    }
  }

  String? _readBarcodeValue(Barcode barcode) {
    final raw = barcode.rawValue?.trim();
    if (raw != null && raw.isNotEmpty) return raw;

    final display = barcode.displayValue?.trim();
    if (display != null && display.isNotEmpty) return display;

    final url = barcode.url?.url.trim();
    if (url != null && url.isNotEmpty) return url;

    return null;
  }

  @override
  void dispose() {
    unawaited(_barcodesSubscription?.cancel());
    unawaited(_controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: SizedBox(
        width: double.infinity,
        height: 411,
        child: MobileScanner(
          controller: _controller,
          fit: BoxFit.cover,
          useAppLifecycleState: false,
          errorBuilder: (context, error) {
            return ColoredBox(
              color: AppColors.qrCardBackground,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    error.errorDetails?.message ?? error.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
