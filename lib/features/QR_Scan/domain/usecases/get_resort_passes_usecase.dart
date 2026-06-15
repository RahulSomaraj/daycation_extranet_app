import 'package:extranet_app/features/QR_Scan/domain/entities/resort_pass_inventory.dart';
import 'package:extranet_app/features/QR_Scan/domain/repo/resort_pass_repository.dart';

class GetResortPassesUseCase {
  GetResortPassesUseCase(this._repository);

  final ResortPassRepository _repository;

  Future<ResortPassInventory> call(int passId) {
    return _repository.getResortPasses(passId);
  }
}
