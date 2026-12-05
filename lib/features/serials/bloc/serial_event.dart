import 'package:equatable/equatable.dart';

abstract class SerialEvent extends Equatable {
  const SerialEvent();
  @override
  List<Object?> get props => [];
}

class SerialsFetched extends SerialEvent {
  final String? statusFilter;
  const SerialsFetched({this.statusFilter});
  @override
  List<Object?> get props => [statusFilter];
}

class WalkInSerialAdded extends SerialEvent {
  final String customerName;
  final String customerPhone;
  final int guestCount;
  final List<String> serviceIds;
  final String notes;
  const WalkInSerialAdded({
    required this.customerName,
    this.customerPhone = '',
    this.guestCount = 1,
    required this.serviceIds,
    this.notes = '',
  });
  @override
  List<Object?> get props => [customerName, customerPhone, guestCount, serviceIds, notes];
}

class SerialStatusUpdated extends SerialEvent {
  final String serialId;
  final String status;
  final String? assignedSeat;
  final String? assignedBarber;
  final String? paymentMethod;
  final double? paidAmount;
  const SerialStatusUpdated({
    required this.serialId,
    required this.status,
    this.assignedSeat,
    this.assignedBarber,
    this.paymentMethod,
    this.paidAmount,
  });
  @override
  List<Object?> get props => [serialId, status, assignedSeat, assignedBarber, paymentMethod, paidAmount];
}

class DailySerialsReset extends SerialEvent {
  const DailySerialsReset();
}

class SerialCustomerBlocked extends SerialEvent {
  final String serialId;
  const SerialCustomerBlocked(this.serialId);
  @override
  List<Object?> get props => [serialId];
}
