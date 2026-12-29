import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:kairos_app/core/network/api_exception.dart';
import 'package:kairos_app/features/auth/data/auth_repository.dart';
import 'package:kairos_app/shared/models/kairos_user.dart';
import 'package:kairos_app/shared/services/secure_token_storage.dart';

enum AuthStatus {
  initial,
  authenticated,
  unauthenticated,
}

class AuthState {
  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.isSubmitting = false,
    this.errorMessage,
    this.fieldErrors = const {},
  });

  final AuthStatus status;
  final KairosUser? user;
  final bool isSubmitting;
  final String? errorMessage;
  final Map<String, List<String>> fieldErrors;

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && user != null;

  String? firstErrorFor(String field) {
    final list = fieldErrors[field];
    return (list != null && list.isNotEmpty) ? list.first : null;
  }

  AuthState copyWith({
    AuthStatus? status,
    KairosUser? user,
    bool clearUser = false,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    Map<String, List<String>>? fieldErrors,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      fieldErrors: clearError ? const {} : (fieldErrors ?? this.fieldErrors),
    );
  }
}

class AuthViewModel extends Notifier<AuthState> {
  @override
  AuthState build() {
    Future.microtask(restoreSession);
    return const AuthState();
  }

  AuthRepository get _repository => ref.read(authRepositoryProvider);
  TokenStorage get _tokenStorage => ref.read(tokenStorageProvider);

  Future<void> restoreSession() async {
    try {
      final storedToken = await _tokenStorage.readToken();
      if (storedToken == null || storedToken.isEmpty) {
        state = const AuthState(status: AuthStatus.unauthenticated);
        return;
      }

      final user = await _repository.fetchCurrentUser();
      state = AuthState(
        status: AuthStatus.authenticated,
        user: user,
      );
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await _tokenStorage.deleteToken();
      }
      state = const AuthState(status: AuthStatus.unauthenticated);
    } catch (_) {
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final session = await _repository.login(
        email: email,
        password: password,
      );
      await _tokenStorage.writeToken(session.token);
      state = AuthState(
        status: AuthStatus.authenticated,
        user: session.user,
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        isSubmitting: false,
        errorMessage: e.message,
        fieldErrors: e.fieldErrors,
      );
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final session = await _repository.register(
        name: name,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      await _tokenStorage.writeToken(session.token);
      state = AuthState(
        status: AuthStatus.authenticated,
        user: session.user,
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        isSubmitting: false,
        errorMessage: e.message,
        fieldErrors: e.fieldErrors,
      );
      return false;
    }
  }

  void updateAuthenticatedUser(KairosUser user) {
    state = state.copyWith(
      status: AuthStatus.authenticated,
      user: user,
      clearError: true,
    );
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  Future<void> logout() async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      await _repository.logout();
    } catch (_) {
      // Aunque falle la red al cerrar sesión, limpiamos el token local.
    } finally {
      await _tokenStorage.deleteToken();
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }
}

final authViewModelProvider = NotifierProvider<AuthViewModel, AuthState>(
  AuthViewModel.new,
);
