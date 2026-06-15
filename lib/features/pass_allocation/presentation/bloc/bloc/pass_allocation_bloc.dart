import 'package:extranet_app/features/QR_Scan/domain/failures/reservation_failure.dart';
import 'package:extranet_app/features/pass_allocation/domain/usecases/checkout_reservation_usecase.dart';
import 'package:extranet_app/features/pass_allocation/domain/usecases/check_in_reservation_usecase.dart';
import 'package:extranet_app/features/pass_allocation/presentation/bloc/bloc/pass_allocation_event.dart';
import 'package:extranet_app/features/pass_allocation/presentation/bloc/bloc/pass_allocation_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PassAllocationBloc extends Bloc<PassAllocationEvent, PassAllocationState> {
  PassAllocationBloc({
    required CheckInReservationUseCase checkInReservation,
    required CheckoutReservationUseCase checkoutReservation,
  })
      : _checkInReservation = checkInReservation,
        _checkoutReservation = checkoutReservation,
        super(const PassAllocationInitial()) {
    on<PassAllocationCheckInSubmitted>(_onCheckInSubmitted);
    on<PassAllocationCheckoutSubmitted>(_onCheckoutSubmitted);
  }

  final CheckInReservationUseCase _checkInReservation;
  final CheckoutReservationUseCase _checkoutReservation;

  Future<void> _onCheckInSubmitted(
    PassAllocationCheckInSubmitted event,
    Emitter<PassAllocationState> emit,
  ) async {
    emit(const PassAllocationSubmitting());
    try {
      await _checkInReservation(
        reservationId: event.reservationId,
        passes: event.passes,
      );
      emit(const PassAllocationSubmitSuccess('Check-in successful'));
    } on ReservationFailure catch (e) {
      emit(PassAllocationSubmitFailure(e.message));
    } catch (e) {
      emit(PassAllocationSubmitFailure('Failed to check in: $e'));
    }
    emit(const PassAllocationInitial());
  }

  Future<void> _onCheckoutSubmitted(
    PassAllocationCheckoutSubmitted event,
    Emitter<PassAllocationState> emit,
  ) async {
    emit(const PassAllocationSubmitting());
    try {
      await _checkoutReservation(
        reservationId: event.reservationId,
        passes: event.passes,
      );
      emit(const PassAllocationCheckoutSuccess('Check-out successful'));
    } on ReservationFailure catch (e) {
      emit(PassAllocationSubmitFailure(e.message));
    } catch (e) {
      emit(PassAllocationSubmitFailure('Failed to check out: $e'));
    }
    emit(const PassAllocationInitial());
  }
}
