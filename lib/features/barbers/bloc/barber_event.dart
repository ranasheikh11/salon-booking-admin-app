import 'package:equatable/equatable.dart';

abstract class BarberEvent extends Equatable {
  const BarberEvent();
  @override
  List<Object?> get props => [];
}

class BarbersFetched extends BarberEvent {
  const BarbersFetched();
}

class BarberSaved extends BarberEvent {
  final String? id;
  final Map<String, dynamic> payload;
  const BarberSaved({this.id, required this.payload});
  @override
  List<Object?> get props => [id, payload];
}

class BarberDutyUpdated extends BarberEvent {
  final String id;
  final String dutyStatus;
  const BarberDutyUpdated({required this.id, required this.dutyStatus});
  @override
  List<Object?> get props => [id, dutyStatus];
}

class BarberDeleted extends BarberEvent {
  final String id;
  const BarberDeleted(this.id);
  @override
  List<Object?> get props => [id];
}
