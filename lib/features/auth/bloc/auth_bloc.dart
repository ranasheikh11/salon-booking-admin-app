import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/fcm_service.dart';
import '../data/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository repo;
  final FcmService fcm;

  AuthBloc({required this.repo, FcmService? fcm})
      : fcm = fcm ?? FcmService(),
        super(const AuthState()) {
    on<AuthCheckRequested>(_onCheck);
    on<AuthLoginRequested>(_onLogin);
    on<AuthLogoutRequested>(_onLogout);
    on<AuthSessionExpired>(_onExpired);
  }

  Future<void> _onCheck(AuthCheckRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(status: AuthStatus.loading));
    if (kDebugMode) debugPrint('[AUTH] Checking saved admin session...');
    final admin = await repo.restoreSession();
    if (admin != null) {
      if (kDebugMode) debugPrint('[AUTH] Session restored for ${admin.email}');
      emit(state.copyWith(status: AuthStatus.authenticated, admin: admin));
      await _syncFcmToken();
    } else {
      if (kDebugMode) debugPrint('[AUTH] No active admin session found');
      emit(const AuthState(status: AuthStatus.unauthenticated));
    }
  }

  Future<void> _onLogin(AuthLoginRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(status: AuthStatus.loading));
    if (kDebugMode) debugPrint('[AUTH] Login requested for ${event.email}');
    final res = await repo.login(email: event.email, password: event.password);
    if (res.success && res.data != null) {
      if (kDebugMode) debugPrint('[AUTH] Login success: ${res.data!.email}');
      emit(state.copyWith(status: AuthStatus.authenticated, admin: res.data));
      await _syncFcmToken();
    } else {
      if (kDebugMode) debugPrint('[AUTH] Login failed: ${res.message}');
      emit(state.copyWith(status: AuthStatus.failure, errorMessage: res.message));
    }
  }

  Future<void> _onLogout(AuthLogoutRequested event, Emitter<AuthState> emit) async {
    final token = await fcm.getToken();
    if (token != null) await repo.removeFcmToken(token).catchError((_) {});
    await repo.logout();
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  Future<void> _onExpired(AuthSessionExpired event, Emitter<AuthState> emit) async {
    await repo.logout();
    emit(const AuthState(
      status: AuthStatus.unauthenticated,
      errorMessage: 'সেশনের মেয়াদ শেষ হয়েছে, আবার লগইন করুন।',
    ));
  }

  Future<void> _syncFcmToken() async {
    final token = await fcm.getToken();
    if (token != null && token.isNotEmpty) {
      await repo.registerFcmToken(token).catchError((_) {});
    }
  }
}
