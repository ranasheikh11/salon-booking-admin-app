import 'package:equatable/equatable.dart';

abstract class SeatEvent extends Equatable {
  const SeatEvent();
  @override
  List<Object?> get props => [];
}

class SeatsFetched extends SeatEvent {
  const SeatsFetched();
}

class SeatCreated extends SeatEvent {
  final Map<String, dynamic> payload;
  const SeatCreated(this.payload);
  @override
  List<Object?> get props => [payload];
}

class SeatStatusUpdated extends SeatEvent {
  final String id;
  final String status;
  const SeatStatusUpdated({required this.id, required this.status});
  @override
  List<Object?> get props => [id, status];
}

class SeatDeleted extends SeatEvent {
  final String id;
  const SeatDeleted(this.id);
  @override
  List<Object?> get props => [id];
}
