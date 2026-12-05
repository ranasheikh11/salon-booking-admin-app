import 'package:equatable/equatable.dart';
import '../data/admin_model.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, failure }

class AuthState extends Equatable {
  final AuthStatus status;
  final AdminModel? admin;
  final String errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.admin,
    this.errorMessage = '',
  });

  AuthState copyWith({
    AuthStatus? status,
    AdminModel? admin,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      admin: admin ?? this.admin,
      errorMessage: errorMessage ?? '',
    );
  }

  @override
  List<Object?> get props => [status, admin, errorMessage];
}
