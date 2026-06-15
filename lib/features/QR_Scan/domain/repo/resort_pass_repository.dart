import 'package:extranet_app/features/QR_Scan/domain/entities/resort_pass_inventory.dart';

abstract interface class ResortPassRepository {
  Future<ResortPassInventory> getResortPasses(int passId);
}
