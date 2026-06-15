import 'package:extranet_app/core/config/reservation_api_paths.dart';
import 'package:extranet_app/core/network/network_client.dart';
import 'package:extranet_app/features/QR_Scan/data/models/reservation_api_response.dart';
import 'package:extranet_app/features/QR_Scan/domain/entities/reservation.dart';
import 'package:extranet_app/features/QR_Scan/domain/failures/reservation_failure.dart';
import 'package:extranet_app/features/QR_Scan/domain/repo/reservation_repository.dart';

class ReservationRepositoryImpl implements ReservationRepository {
  ReservationRepositoryImpl({required NetworkClient networkClient})
      : _networkClient = networkClient;

  final NetworkClient _networkClient;

  @override
  Future<Reservation> getByConfirmationNumber(String confirmationNumber) async {
    try {
      final encoded = Uri.encodeComponent(confirmationNumber);
      final body = await _networkClient.get(
        '${ReservationApiPaths.byConfirmation}/$encoded',
      );

      final parsed = ReservationApiResponse.fromJson(body);
      if (!parsed.status || parsed.data == null) {
        throw ReservationFailure(
          parsed.message.isEmpty ? 'Unable to fetch reservation' : parsed.message,
        );
      }

      return parsed.data!.toEntity();
    } on ReservationFailure {
      rethrow;
    } on NetworkException catch (e) {
      throw ReservationFailure(e.message);
    }
  }
}
