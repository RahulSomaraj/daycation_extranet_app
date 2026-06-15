import 'package:extranet_app/core/config/network_config.dart';

class AppConfig {
  // static const String _appMode =
  //     String.fromEnvironment('APP_MODE', defaultValue: 'onm');
  static const String _appMode = String.fromEnvironment(
    'APP_MODE',
    defaultValue: 'prod',
  );
  static final bool isONM = _appMode == 'prod';
  static final bool isStage = _appMode == 'stage';

  static final googleApiKey = '';

  static final baseUrl = NetworkConfig.apiBaseUrl;
  static final apiVersion = "/api/v2";

  static final apiURL = baseUrl + apiVersion;

  static final homeEndPoint = "/customer/dashboard";
  static final refreshTokenEndPoint = "/customer/refresh-token";
}
