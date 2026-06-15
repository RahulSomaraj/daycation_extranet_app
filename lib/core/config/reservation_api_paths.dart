abstract final class ReservationApiPaths {
  ReservationApiPaths._();

  static const byConfirmation = 'reservations/confirmation';
  static String checkIn(int reservationId) =>
      'reservations/$reservationId/check-in';
  static String complete(int reservationId) =>
      'reservations/$reservationId/complete';
  static String resortPasses(int id) => 'resortpass/$id/passes';
}
