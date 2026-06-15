class Reservation {
  const Reservation({
    required this.id,
    required this.confirmationNumber,
    required this.status,
    required this.checkIn,
    this.reservationDate,
    required this.propertyName,
    required this.guestName,
    required this.items,
    this.passes = const [],
  });

  final int id;
  final String confirmationNumber;
  final String status;
  final DateTime? checkIn;
  final String? reservationDate;
  final String propertyName;
  final String guestName;
  final List<ReservationItem> items;
  final List<ReservationPassSummary> passes;

  /// Whether this pass type is checked in per API `passes[].checkedIn`.
  bool isCheckedInForPass(int passId) {
    for (final p in passes) {
      if (p.passId == passId) return p.checkedIn;
    }
    return false;
  }

  List<String> allocatedPassCodesForPass(int passId) {
    for (final p in passes) {
      if (p.passId != passId) continue;
      return p.passInstances
          .map((instance) => instance.passCode.trim())
          .where((code) => code.isNotEmpty)
          .toSet()
          .toList();
    }
    return const <String>[];
  }
}

class ReservationPassSummary {
  const ReservationPassSummary({
    required this.passId,
    required this.checkedIn,
    required this.passInstances,
  });

  final int passId;
  final bool checkedIn;
  final List<ReservationPassInstance> passInstances;

  List<int> get passInstanceIds => passInstances.map((e) => e.id).toList();
}

class ReservationPassInstance {
  const ReservationPassInstance({required this.id, required this.passCode});

  final int id;
  final String passCode;
}

class ReservationItem {
  const ReservationItem({
    required this.id,
    required this.passId,
    required this.passName,
    this.passThumbnail,
    required this.guestType,
    required this.quantity,
    required this.totalPrice,
  });

  final int id;
  final int passId;
  final String passName;
  final String? passThumbnail;
  final String guestType;
  final int quantity;
  final double totalPrice;
}
