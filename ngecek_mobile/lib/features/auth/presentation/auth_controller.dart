import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../data/auth_repository.dart';
import '../data/user_model.dart';

/// Status sesi pengguna untuk router dan layar.
class AuthState {
  const AuthState({this.user, this.initializing = false});

  final AppUser? user;
  final bool initializing;

  bool get isLoggedIn => user != null;
  bool get isAdmin => user?.isAdmin ?? false;
  bool get isMahasiswa => user?.isMahasiswa ?? false;

  AuthState copyWith({
    AppUser? user,
    bool clearUser = false,
    bool? initializing,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      initializing: initializing ?? this.initializing,
    );
  }
}

/// Pengelola state autentikasi global.
class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    ref.read(unauthorizedHandlerProvider).onUnauthorized = () async {
      state = const AuthState();
    };
    Future.microtask(_restore);
    return const AuthState(initializing: true);
  }

  Future<void> _restore() async {
    try {
      final user = await ref.read(authRepositoryProvider).restoreSession();
      state = AuthState(user: user);
    } catch (_) {
      state = const AuthState();
    }
  }

  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    final user = await ref
        .read(authRepositoryProvider)
        .login(email: email, password: password);
    state = AuthState(user: user);
    return user;
  }

  Future<AppUser> register({
    required String nama,
    required String email,
    required String nim,
    required String password,
    required String passwordConfirmation,
  }) async {
    final user = await ref.read(authRepositoryProvider).register(
      nama: nama,
      email: email,
      nim: nim,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
    state = AuthState(user: user);
    return user;
  }

  Future<void> updateProfile({
    required String nama,
    required String email,
  }) async {
    final updated = await ref
        .read(authRepositoryProvider)
        .updateProfile(nama: nama, email: email);
    state = AuthState(user: updated);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    await ref.read(authRepositoryProvider).changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
      newPasswordConfirmation: newPasswordConfirmation,
    );
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AuthState();
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

/// Notifier ringan yang memicu GoRouter mengevaluasi ulang redirect
/// setiap kali status login/role berubah.
final routerRefreshProvider = Provider<ValueNotifier<int>>((ref) {
  final notifier = ValueNotifier<int>(0);
  ref.listen<AuthState>(authControllerProvider, (_, _) {
    notifier.value++;
  });
  ref.onDispose(notifier.dispose);
  return notifier;
});
