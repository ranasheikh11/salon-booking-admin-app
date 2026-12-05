import 'package:equatable/equatable.dart';
import '../data/service_model.dart';

enum ServiceViewStatus { initial, loading, success, failure }

class ServiceState extends Equatable {
  final ServiceViewStatus viewStatus;
  final List<ServiceModel> services;
  final bool actionLoading;
  final String togglingId;
  final String message;
  final String errorMessage;

  const ServiceState({
    this.viewStatus = ServiceViewStatus.initial,
    this.services = const [],
    this.actionLoading = false,
    this.togglingId = '',
    this.message = '',
    this.errorMessage = '',
  });

  ServiceState copyWith({
    ServiceViewStatus? viewStatus,
    List<ServiceModel>? services,
    bool? actionLoading,
    String? togglingId,
    String? message,
    String? errorMessage,
  }) {
    return ServiceState(
      viewStatus: viewStatus ?? this.viewStatus,
      services: services ?? this.services,
      actionLoading: actionLoading ?? this.actionLoading,
      togglingId: togglingId ?? this.togglingId,
      message: message ?? '',
      errorMessage: errorMessage ?? '',
    );
  }

  @override
  List<Object?> get props => [viewStatus, services, actionLoading, togglingId, message, errorMessage];
}
