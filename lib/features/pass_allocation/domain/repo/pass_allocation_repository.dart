abstract interface class PassAllocationRepository {
  Future<void> checkInReservation({
    required int reservationId,
    required List<CheckInPassSelection> passes,
  });

  Future<void> checkoutReservation({
    required int reservationId,
    required List<CheckInPassSelection> passes,
  });
}

class CheckInPassSelection {
  const CheckInPassSelection({
    required this.passId,
    required this.passInstanceIds,
  });

  final int passId;
  final List<int> passInstanceIds;
}
