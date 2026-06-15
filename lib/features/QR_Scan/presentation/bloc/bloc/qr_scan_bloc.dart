import 'dart:convert';

import 'package:extranet_app/core/network/network_client.dart';
import 'package:extranet_app/features/QR_Scan/domain/failures/reservation_failure.dart';
import 'package:extranet_app/features/QR_Scan/domain/usecases/get_reservation_by_confirmation_usecase.dart';
import 'package:extranet_app/features/QR_Scan/presentation/bloc/bloc/qr_scan_event.dart';
import 'package:extranet_app/features/QR_Scan/presentation/bloc/bloc/qr_scan_state.dart';
import 'package:extranet_app/features/QR_Scan/presentation/qr_scan_error_messages.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class QrScanBloc extends Bloc<QrScanEvent, QrScanState> {
  QrScanBloc({required GetReservationByConfirmationUseCase getReservation})
    : _getReservation = getReservation,
      super(QrScanIdle()) {
    on<QrScanStarted>((event, emit) => emit(QrScannerActive()));
    on<QrCodeDetected>(_onQrDetected, transformer: _droppable());
  }

  final GetReservationByConfirmationUseCase _getReservation;
  bool _lookupInProgress = false;

  /// Ignore additional QR reads while a lookup is already running.
  EventTransformer<QrCodeDetected> _droppable() {
    return (events, mapper) => events.asyncExpand(mapper);
  }

  Future<void> _onQrDetected(
    QrCodeDetected event,
    Emitter<QrScanState> emit,
  ) async {
    if (_lookupInProgress || state is QrScanLoading) return;
    if (state is! QrScannerActive) return;

    _lookupInProgress = true;
    try {
      final confirmationNumber = _extractConfirmationNumber(event.rawValue);
      if (confirmationNumber.isEmpty) {
        _emitScanFailure(emit, QrScanErrorMessages.invalidQrCode);
        return;
      }
      debugPrint('Scanned confirmationNumber: $confirmationNumber');

      emit(QrScanLoading());
      final reservation = await _getReservation(confirmationNumber);
      debugPrint('Reservation loaded for $confirmationNumber');
      emit(QrScanSuccess(reservation));
    } on ReservationFailure catch (e) {
      debugPrint('Reservation lookup failed: ${e.message}');
      _emitScanFailure(
        emit,
        QrScanErrorMessages.forLookupFailure(e.message),
      );
    } on NetworkException catch (e) {
      debugPrint(
        'Reservation lookup network error: ${e.message} (${e.statusCode})',
      );
      _emitScanFailure(
        emit,
        QrScanErrorMessages.forLookupFailure(
          e.message,
          statusCode: e.statusCode,
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('Reservation lookup error: $e\n$stackTrace');
      _emitScanFailure(emit, QrScanErrorMessages.forUnknownError());
    } finally {
      _lookupInProgress = false;
    }
  }

  void _emitScanFailure(Emitter<QrScanState> emit, String message) {
    emit(QrScanFailure(message));
    if (!emit.isDone) {
      emit(QrScanIdle());
    }
  }

  String _extractConfirmationNumber(String rawValue) {
    final trimmed = rawValue.trim();
    if (trimmed.isEmpty) return '';

    if (trimmed.startsWith('{')) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is Map) {
          final map = Map<String, dynamic>.from(decoded);
          for (final key in [
            'confirmationNumber',
            'confirmation_number',
            'confirmation',
          ]) {
            final value = map[key]?.toString().trim();
            if (value != null && value.isNotEmpty) return value;
          }
        }
      } catch (_) {}
    }

    final uri = Uri.tryParse(trimmed);
    if (uri != null && uri.hasScheme) {
      for (final key in [
        'confirmationNumber',
        'confirmation_number',
        'confirmation',
      ]) {
        final value = uri.queryParameters[key]?.trim();
        if (value != null && value.isNotEmpty) return value;
      }
      final lastSegment = uri.pathSegments.lastOrNull?.trim();
      if (lastSegment != null && lastSegment.isNotEmpty) return lastSegment;
    }

    return trimmed;
  }
}
