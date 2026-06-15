import 'package:extranet_app/core/config/reservation_api_paths.dart';
import 'package:extranet_app/core/network/network_client.dart';
import 'package:extranet_app/features/QR_Scan/data/models/resort_pass_inventory_response.dart';
import 'package:extranet_app/features/QR_Scan/domain/entities/resort_pass_inventory.dart';
import 'package:extranet_app/features/QR_Scan/domain/failures/reservation_failure.dart';
import 'package:extranet_app/features/QR_Scan/domain/repo/resort_pass_repository.dart';

class ResortPassRepositoryImpl implements ResortPassRepository {
  ResortPassRepositoryImpl({required NetworkClient networkClient})
    : _networkClient = networkClient;

  final NetworkClient _networkClient;

  @override
  Future<ResortPassInventory> getResortPasses(int passId) async {
    try {
      final body = await _networkClient.get(
        ReservationApiPaths.resortPasses(passId),
      );
      final parsed = ResortPassInventoryResponse.fromJson(body);
      if (!parsed.status || parsed.data == null) {
        throw ReservationFailure(
          parsed.message.isEmpty
              ? 'Unable to fetch pass inventory'
              : parsed.message,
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
