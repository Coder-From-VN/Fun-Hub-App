import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/user.dart';
import 'api_client.dart';

/// Owns the login/refresh/logout calls against FunHub.Api's Identity module
/// and the secure-storage read/write of the token pair. Not called from
/// anywhere yet — auth is deferred until the backend endpoints are confirmed.
class AuthService {
  AuthService({ApiClient? apiClient, FlutterSecureStorage? secureStorage})
    : _apiClient = apiClient ?? ApiClient(),
      _secureStorage = secureStorage ?? const FlutterSecureStorage();

  static const _accessTokenKey = 'accessToken';
  static const _refreshTokenKey = 'refreshToken';

  final ApiClient _apiClient;
  final FlutterSecureStorage _secureStorage;

  // TODO: wire real auth flow — POST to FunHub.Api's
  // /api/identity/login with email+password, store the returned
  // accessToken/refreshToken via _secureStorage, and return the logged-in User.
  Future<User> login({required String email, required String password}) async {
    throw UnimplementedError(
      'Auth is deferred — FunHub.Api Identity login endpoint is not wired up yet.',
    );
  }

  // TODO: wire real auth flow — POST the stored refreshToken to
  // /api/identity/refresh and persist the new accessToken on success.
  Future<bool> silentRefresh() async {
    return false;
  }

  Future<void> logout() async {
    await _secureStorage.delete(key: _accessTokenKey);
    await _secureStorage.delete(key: _refreshTokenKey);
  }
}
