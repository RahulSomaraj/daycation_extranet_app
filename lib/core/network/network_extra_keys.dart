/// Keys for [RequestOptions.extra] consumed by [AuthInterceptor].
abstract final class NetworkExtraKeys {
  NetworkExtraKeys._();

  /// Do not attach Authorization; do not run refresh-retry on 401 (login / refresh calls).
  static const skipAuthInterceptor = 'skipAuthInterceptor';
}
