import 'package:equatable/equatable.dart';
import '../data/barber_model.dart';

enum BarberStatus { initial, loading, success, failure }

class BarberState extends Equatable {
  final BarberStatus status;
  final List<BarberModel> barbers;
  final bool actionLoading;
  final String message;
  final String errorMessage;

  const BarberState({
    this.status = BarberStatus.initial,
    this.barbers = const [],
    this.actionLoading = false,
    this.message = '',
    this.errorMessage = '',
  });

  BarberState copyWith({
    BarberStatus? status,
    List<BarberModel>? barbers,
    bool? actionLoading,
    String? message,
    String? errorMessage,
  }) {
    return BarberState(
      status: status ?? this.status,
      barbers: barbers ?? this.barbers,
      actionLoading: actionLoading ?? this.actionLoading,
      message: message ?? '',
      errorMessage: errorMessage ?? '',
    );
  }

  @override
  List<Object?> get props => [status, barbers, actionLoading, message, errorMessage];
}
