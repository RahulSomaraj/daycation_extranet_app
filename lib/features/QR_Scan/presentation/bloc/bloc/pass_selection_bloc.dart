import 'package:extranet_app/features/QR_Scan/domain/failures/reservation_failure.dart';
import 'package:extranet_app/features/QR_Scan/domain/usecases/get_resort_passes_usecase.dart';
import 'package:extranet_app/features/QR_Scan/presentation/bloc/bloc/pass_selection_event.dart';
import 'package:extranet_app/features/QR_Scan/presentation/bloc/bloc/pass_selection_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PassSelectionBloc extends Bloc<PassSelectionEvent, PassSelectionState> {
  PassSelectionBloc({required GetResortPassesUseCase getResortPasses})
    : _getResortPasses = getResortPasses,
      super(const PassSelectionState()) {
    on<PassCardSelected>(_onSelected);
    on<AllocatePassPressed>(_onAllocatePressed);
  }

  final GetResortPassesUseCase _getResortPasses;

  void _onSelected(PassCardSelected event, Emitter<PassSelectionState> emit) {
    emit(state.copyWith(selectedPassId: event.passId, clearMessage: true));
  }

  Future<void> _onAllocatePressed(
    AllocatePassPressed event,
    Emitter<PassSelectionState> emit,
  ) async {
    final selectedId = state.selectedPassId;
    if (selectedId == null) {
      emit(state.copyWith(message: 'Please select a pass to allocate'));
      emit(state.copyWith(clearMessage: true));
      return;
    }

    emit(state.copyWith(loading: true, clearMessage: true));
    try {
      final inventory = await _getResortPasses(selectedId);
      emit(state.copyWith(loading: false, inventory: inventory));
    } on ReservationFailure catch (e) {
      emit(state.copyWith(loading: false, message: e.message));
      emit(state.copyWith(clearMessage: true));
    } catch (e) {
      emit(state.copyWith(loading: false, message: e.toString()));
      emit(state.copyWith(clearMessage: true));
    }
  }
}
