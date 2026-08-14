import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/user.dart';

part 'auth_provider.g.dart';

class AuthState {
  const AuthState({required this.isAuthenticated, this.user});

  const AuthState.unauthenticated() : this(isAuthenticated: false);

  final bool isAuthenticated;
  final User? user;
}

@riverpod
class Auth extends _$Auth {
  @override
  AuthState build() {
    // TODO: wire real auth flow — on startup, check flutter_secure_storage
    // for a saved token and attempt a silent refresh via AuthService instead
    // of defaulting to this authenticated mock user.
    return const AuthState(
      isAuthenticated: true,
      user: User(id: 'mock-user', email: 'dev@funhub.local', displayName: 'Dev User'),
    );
  }

  void logout() {
    // TODO: wire real auth flow — call AuthService.logout() to clear tokens
    // from secure storage before resetting state.
    state = const AuthState.unauthenticated();
  }
}
