import 'package:dio/dio.dart';
import 'package:extranet_app/app/router/app_router.dart';
import 'package:extranet_app/core/auth/auth_session_notifier.dart';
import 'package:extranet_app/core/auth/auth_token_storage.dart';
import 'package:extranet_app/core/config/network_config.dart';
import 'package:extranet_app/core/network/auth_interceptor.dart';
import 'package:extranet_app/core/network/dio_network_client.dart';
import 'package:extranet_app/core/network/dio_factory.dart';
import 'package:extranet_app/core/network/network_client.dart';
import 'package:extranet_app/features/QR_Scan/data/repo/reservation_repository_impl.dart';
import 'package:extranet_app/features/QR_Scan/data/repo/resort_pass_repository_impl.dart';
import 'package:extranet_app/features/QR_Scan/domain/repo/reservation_repository.dart';
import 'package:extranet_app/features/QR_Scan/domain/repo/resort_pass_repository.dart';
import 'package:extranet_app/features/QR_Scan/domain/usecases/get_reservation_by_confirmation_usecase.dart';
import 'package:extranet_app/features/QR_Scan/domain/usecases/get_resort_passes_usecase.dart';
import 'package:extranet_app/features/login/data/repo/auth_repository_impl.dart';
import 'package:extranet_app/features/login/domain/repo/auth_repository.dart';
import 'package:extranet_app/features/login/domain/usecases/login_usecase.dart';
import 'package:extranet_app/features/pass_allocation/data/repo/pass_allocation_repository_impl.dart';
import 'package:extranet_app/features/pass_allocation/domain/repo/pass_allocation_repository.dart';
import 'package:extranet_app/features/pass_allocation/domain/usecases/check_in_reservation_usecase.dart';
import 'package:extranet_app/features/pass_allocation/domain/usecases/checkout_reservation_usecase.dart';

/// Wires core network + feature repositories/use cases. Call [init] before [runApp].
abstract final class AppDependencies {
  AppDependencies._();

  static late final AuthSessionNotifier authSession;
  static late final AuthTokenStorage authTokenStorage;
  static late final Dio dio;
  static late final NetworkClient networkClient;
  static late final AuthRepository authRepository;
  static late final ReservationRepository reservationRepository;
  static late final ResortPassRepository resortPassRepository;
  static late final PassAllocationRepository passAllocationRepository;
  static late final LoginUseCase loginUseCase;
  static late final GetReservationByConfirmationUseCase
      getReservationByConfirmationUseCase;
  static late final GetResortPassesUseCase getResortPassesUseCase;
  static late final CheckInReservationUseCase checkInReservationUseCase;
  static late final CheckoutReservationUseCase checkoutReservationUseCase;

  static void init() {
    authSession = AuthSessionNotifier();
    authTokenStorage = SecureAuthTokenStorage();

    dio = DioFactory.create(baseUrl: NetworkConfig.apiBaseUrl);
    networkClient = DioNetworkClient(dio: dio);

    dio.interceptors.insert(
      0,
      AuthInterceptor(
        dio: dio,
        tokenStorage: authTokenStorage,
        navigatorKey: AppRouter.rootNavigatorKey,
        onSessionCleared: authSession.markLoggedOut,
      ),
    );

    authRepository = AuthRepositoryImpl(
      networkClient: networkClient,
      tokenStorage: authTokenStorage,
      onSessionEstablished: authSession.markLoggedIn,
    );
    reservationRepository =
        ReservationRepositoryImpl(networkClient: networkClient);
    resortPassRepository = ResortPassRepositoryImpl(networkClient: networkClient);
    passAllocationRepository = PassAllocationRepositoryImpl(
      networkClient: networkClient,
    );
    loginUseCase = LoginUseCase(authRepository);
    getReservationByConfirmationUseCase =
        GetReservationByConfirmationUseCase(reservationRepository);
    getResortPassesUseCase = GetResortPassesUseCase(resortPassRepository);
    checkInReservationUseCase = CheckInReservationUseCase(
      passAllocationRepository,
    );
    checkoutReservationUseCase = CheckoutReservationUseCase(
      passAllocationRepository,
    );
  }

  /// Load persisted tokens before creating [GoRouter] ([AppRouter.initRouter]).
  static Future<void> bootstrapSession() async {
    await authSession.bootstrap(authTokenStorage);
  }
}
