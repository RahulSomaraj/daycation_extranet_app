import 'package:extranet_app/features/QR_Scan/domain/entities/resort_pass_inventory.dart';
import 'package:meta/meta.dart';

@immutable
class PassSelectionState {
  const PassSelectionState({
    this.selectedPassId,
    this.loading = false,
    this.inventory,
    this.message,
  });

  final int? selectedPassId;
  final bool loading;
  final ResortPassInventory? inventory;
  final String? message;

  PassSelectionState copyWith({
    int? selectedPassId,
    bool? loading,
    ResortPassInventory? inventory,
    String? message,
    bool clearMessage = false,
  }) {
    return PassSelectionState(
      selectedPassId: selectedPassId ?? this.selectedPassId,
      loading: loading ?? this.loading,
      inventory: inventory ?? this.inventory,
      message: clearMessage ? null : (message ?? this.message),
    );
  }
}
