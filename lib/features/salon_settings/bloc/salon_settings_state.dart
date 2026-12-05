import 'package:equatable/equatable.dart';
import '../data/salon_settings_model.dart';

enum SalonViewStatus { initial, loading, success, failure }

class SalonSettingsState extends Equatable {
  final SalonViewStatus viewStatus;
  final SalonSettingsModel? salon;
  final bool actionLoading;
  final String message;
  final String errorMessage;

  const SalonSettingsState({
    this.viewStatus = SalonViewStatus.initial,
    this.salon,
    this.actionLoading = false,
    this.message = '',
    this.errorMessage = '',
  });

  SalonSettingsState copyWith({
    SalonViewStatus? viewStatus,
    SalonSettingsModel? salon,
    bool? actionLoading,
    String? message,
    String? errorMessage,
  }) {
    return SalonSettingsState(
      viewStatus: viewStatus ?? this.viewStatus,
      salon: salon ?? this.salon,
      actionLoading: actionLoading ?? this.actionLoading,
      message: message ?? '',
      errorMessage: errorMessage ?? '',
    );
  }

  @override
  List<Object?> get props => [viewStatus, salon, actionLoading, message, errorMessage];
}
