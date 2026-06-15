import 'package:extranet_app/features/pass_allocation/domain/repo/pass_allocation_repository.dart';

class CheckoutReservationUseCase {
  CheckoutReservationUseCase(this._repository);

  final PassAllocationRepository _repository;

  Future<void> call({
    required int reservationId,
    required List<CheckInPassSelection> passes,
  }) {
    return _repository.checkoutReservation(
      reservationId: reservationId,
      passes: passes,
    );
  }
}
