import 'package:extranet_app/features/QR_Scan/domain/entities/reservation.dart';
import 'package:extranet_app/features/QR_Scan/domain/repo/reservation_repository.dart';

class GetReservationByConfirmationUseCase {
  GetReservationByConfirmationUseCase(this._repository);

  final ReservationRepository _repository;

  Future<Reservation> call(String confirmationNumber) {
    return _repository.getByConfirmationNumber(confirmationNumber);
  }
}
