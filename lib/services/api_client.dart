import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Thin wrapper around [Dio], centralizing base config and the JWT
/// attach/refresh interceptor so no screen ever touches auth headers directly.
class ApiClient {
  ApiClient({Dio? dio, FlutterSecureStorage? secureStorage})
    : _dio = dio ?? Dio(BaseOptions(baseUrl: _baseUrl)),
      _secureStorage = secureStorage ?? const FlutterSecureStorage() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // TODO: wire real auth flow — this reads whatever AuthService has
          // persisted; until login is implemented no token will be found and
          // requests go out unauthenticated.
          final token = await _secureStorage.read(key: _accessTokenKey);
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          // TODO: wire real auth flow — on a 401, attempt one silent refresh
          // via AuthService and retry the original request; only forward the
          // error (forcing logout) if the refresh itself fails.
          handler.next(error);
        },
      ),
    );
  }

  // TODO: wire real auth flow — point this at the deployed FunHub.Api host.
  static const _baseUrl = 'https://api.funhub.local';
  static const _accessTokenKey = 'accessToken';

  final Dio _dio;
  final FlutterSecureStorage _secureStorage;

  Dio get dio => _dio;
}
