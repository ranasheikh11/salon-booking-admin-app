import 'package:equatable/equatable.dart';
import '../data/daily_summary_model.dart';
import '../data/serial_model.dart';

enum SerialViewStatus { initial, loading, success, failure }

class SerialState extends Equatable {
  final SerialViewStatus viewStatus;
  final List<SerialModel> serials;
  final DailySummaryModel summary;
  final String activeFilter;
  final bool actionLoading;
  final String message;
  final String errorMessage;

  const SerialState({
    this.viewStatus = SerialViewStatus.initial,
    this.serials = const [],
    this.summary = const DailySummaryModel(),
    this.activeFilter = '',
    this.actionLoading = false,
    this.message = '',
    this.errorMessage = '',
  });

  SerialState copyWith({
    SerialViewStatus? viewStatus,
    List<SerialModel>? serials,
    DailySummaryModel? summary,
    String? activeFilter,
    bool? actionLoading,
    String? message,
    String? errorMessage,
  }) {
    return SerialState(
      viewStatus: viewStatus ?? this.viewStatus,
      serials: serials ?? this.serials,
      summary: summary ?? this.summary,
      activeFilter: activeFilter ?? this.activeFilter,
      actionLoading: actionLoading ?? this.actionLoading,
      message: message ?? '',
      errorMessage: errorMessage ?? '',
    );
  }

  @override
  List<Object?> get props => [
        viewStatus,
        serials,
        summary,
        activeFilter,
        actionLoading,
        message,
        errorMessage,
      ];
}
