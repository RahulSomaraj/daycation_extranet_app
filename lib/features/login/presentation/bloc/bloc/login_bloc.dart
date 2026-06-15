import 'package:extranet_app/features/login/domain/failures/login_failure.dart';
import 'package:extranet_app/features/login/domain/usecases/login_usecase.dart';
import 'package:extranet_app/features/login/presentation/bloc/bloc/login_event.dart';
import 'package:extranet_app/features/login/presentation/bloc/bloc/login_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc({required LoginUseCase loginUseCase})
      : _loginUseCase = loginUseCase,
        super(LoginInitial()) {
    on<LoginSubmitted>(_onSubmitted);
  }

  final LoginUseCase _loginUseCase;

  Future<void> _onSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    emit(LoginLoading());
    try {
      final user = await _loginUseCase(
        username: event.username,
        password: event.password,
      );
      emit(LoginSuccess(user));
    } on LoginFailure catch (e) {
      emit(LoginSubmitFailed(e.message));
    } catch (e) {
      emit(LoginSubmitFailed(e.toString()));
    }
  }
}
