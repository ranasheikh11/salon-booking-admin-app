import 'package:equatable/equatable.dart';
import '../data/seat_model.dart';

enum SeatViewStatus { initial, loading, success, failure }

class SeatState extends Equatable {
  final SeatViewStatus viewStatus;
  final List<SeatModel> seats;
  final bool actionLoading;
  final String message;
  final String errorMessage;

  const SeatState({
    this.viewStatus = SeatViewStatus.initial,
    this.seats = const [],
    this.actionLoading = false,
    this.message = '',
    this.errorMessage = '',
  });

  SeatState copyWith({
    SeatViewStatus? viewStatus,
    List<SeatModel>? seats,
    bool? actionLoading,
    String? message,
    String? errorMessage,
  }) {
    return SeatState(
      viewStatus: viewStatus ?? this.viewStatus,
      seats: seats ?? this.seats,
      actionLoading: actionLoading ?? this.actionLoading,
      message: message ?? '',
      errorMessage: errorMessage ?? '',
    );
  }

  @override
  List<Object?> get props => [viewStatus, seats, actionLoading, message, errorMessage];
}
