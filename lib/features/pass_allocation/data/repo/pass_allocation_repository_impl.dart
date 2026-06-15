import 'package:extranet_app/core/config/reservation_api_paths.dart';
import 'package:extranet_app/core/network/network_client.dart';
import 'package:extranet_app/features/QR_Scan/domain/failures/reservation_failure.dart';
import 'package:extranet_app/features/pass_allocation/domain/repo/pass_allocation_repository.dart';

class PassAllocationRepositoryImpl implements PassAllocationRepository {
  PassAllocationRepositoryImpl({required NetworkClient networkClient})
      : _networkClient = networkClient;

  final NetworkClient _networkClient;

  @override
  Future<void> checkInReservation({
    required int reservationId,
    required List<CheckInPassSelection> passes,
  }) async {
    return _submitPasses(
      path: ReservationApiPaths.checkIn(reservationId),
      passes: passes,
      fallbackError: 'Unable to check in reservation',
    );
  }

  @override
  Future<void> checkoutReservation({
    required int reservationId,
    required List<CheckInPassSelection> passes,
  }) async {
    return _submitPasses(
      path: ReservationApiPaths.complete(reservationId),
      passes: passes,
      fallbackError: 'Unable to complete reservation',
    );
  }

  Future<void> _submitPasses({
    required String path,
    required List<CheckInPassSelection> passes,
    required String fallbackError,
  }) async {
    try {
      final body = <String, dynamic>{
        'passes': passes
            .map(
              (selection) => <String, dynamic>{
                'passId': selection.passId,
                'passInstanceIds': selection.passInstanceIds,
              },
            )
            .toList(),
      };
      final response = await _networkClient.post(
        path,
        data: body,
      );

      final success = response['status'] == true;
      if (!success) {
        throw ReservationFailure(
          response['message'] as String? ?? fallbackError,
        );
      }
    } on ReservationFailure {
      rethrow;
    } on NetworkException catch (e) {
      throw ReservationFailure(e.message);
    }
  }
}
