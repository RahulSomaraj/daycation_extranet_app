import 'package:extranet_app/features/QR_Scan/domain/entities/reservation.dart';

abstract interface class ReservationRepository {
  Future<Reservation> getByConfirmationNumber(String confirmationNumber);
}
