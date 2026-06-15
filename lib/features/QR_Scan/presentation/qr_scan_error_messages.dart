/// User-facing copy for QR scan failures (API messages stay in logs only).
abstract final class QrScanErrorMessages {
  QrScanErrorMessages._();

  static const invalidQrCode =
      'This QR code is not valid for check-in. Please scan your reservation QR code.';

  static const reservationNotFound =
      'We could not find a reservation for this QR code. Please check the code and try again.';

  static const networkError =
      'Unable to connect right now. Please check your internet connection and try again.';

  static const genericError =
      'Something went wrong while scanning. Please try again.';

  static String forLookupFailure(String technicalMessage, {int? statusCode}) {
    final normalized = technicalMessage.trim().toLowerCase();

    if (statusCode == 404 ||
        normalized.contains('not found') ||
        normalized.contains('no reservation') ||
        normalized.contains('unable to fetch reservation')) {
      return reservationNotFound;
    }

    if (statusCode != null && statusCode >= 500) {
      return genericError;
    }

    if (normalized.contains('network') ||
        normalized.contains('connection') ||
        normalized.contains('timeout') ||
        normalized.contains('empty response')) {
      return networkError;
    }

    if (normalized.contains('unauthorized') ||
        normalized.contains('forbidden') ||
        statusCode == 401 ||
        statusCode == 403) {
      return 'Your session has expired. Please sign in again and try scanning.';
    }

    return reservationNotFound;
  }

  static String forUnknownError() => genericError;
}
