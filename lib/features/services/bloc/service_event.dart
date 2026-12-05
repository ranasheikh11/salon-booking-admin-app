import 'package:equatable/equatable.dart';

abstract class ServiceEvent extends Equatable {
  const ServiceEvent();
  @override
  List<Object?> get props => [];
}

class ServicesFetched extends ServiceEvent {
  const ServicesFetched();
}

class ServiceSaved extends ServiceEvent {
  final String? id;
  final Map<String, dynamic> payload;
  const ServiceSaved({this.id, required this.payload});
  @override
  List<Object?> get props => [id, payload];
}

class ServiceToggled extends ServiceEvent {
  final String id;
  const ServiceToggled(this.id);
  @override
  List<Object?> get props => [id];
}

class ServiceDeleted extends ServiceEvent {
  final String id;
  const ServiceDeleted(this.id);
  @override
  List<Object?> get props => [id];
}
