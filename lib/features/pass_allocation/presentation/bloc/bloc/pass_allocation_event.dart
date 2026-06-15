import 'package:extranet_app/features/pass_allocation/domain/repo/pass_allocation_repository.dart';

sealed class PassAllocationEvent {
  const PassAllocationEvent();
}

class PassAllocationCheckInSubmitted extends PassAllocationEvent {
  const PassAllocationCheckInSubmitted({
    required this.reservationId,
    required this.passes,
  });

  final int reservationId;
  final List<CheckInPassSelection> passes;
}

class PassAllocationCheckoutSubmitted extends PassAllocationEvent {
  const PassAllocationCheckoutSubmitted({
    required this.reservationId,
    required this.passes,
  });

  final int reservationId;
  final List<CheckInPassSelection> passes;
}
