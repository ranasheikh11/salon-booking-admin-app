import '../../../core/utils/json_parser.dart';

class BookedServiceItem {
  final String serviceId;
  final String name;
  final double price;
  final int durationMinutes;

  const BookedServiceItem({
    required this.serviceId,
    required this.name,
    required this.price,
    required this.durationMinutes,
  });

  factory BookedServiceItem.fromJson(Map<String, dynamic> json) {
    return BookedServiceItem(
      serviceId: JsonParser.asString(json['serviceId']),
      name: JsonParser.asString(json['name'], 'সার্ভিস'),
      price: JsonParser.asDouble(json['price']),
      durationMinutes: JsonParser.asInt(json['durationMinutes'], 20),
    );
  }
}

class SerialModel {
  final String id;
  final int serialNumber;
  final String customerName;
  final String customerPhone;
  final int guestCount;
  final List<BookedServiceItem> services;
  final double totalAmount;
  final int estimatedDuration;
  final String source;
  final String status;
  final String paymentMethod;
  final double paidAmount;
  final String seatLabel;
  final String barberName;
  final String notes;

  const SerialModel({
    required this.id,
    required this.serialNumber,
    required this.customerName,
    required this.customerPhone,
    this.guestCount = 1,
    required this.services,
    required this.totalAmount,
    required this.estimatedDuration,
    required this.source,
    required this.status,
    required this.paymentMethod,
    required this.paidAmount,
    required this.seatLabel,
    required this.barberName,
    required this.notes,
  });

  factory SerialModel.fromJson(Map<String, dynamic> json) {
    final seatMap = JsonParser.asMap(json['assignedSeat']);
    final barberMap = JsonParser.asMap(json['assignedBarber']);
    final list = JsonParser.asList(json['services'])
        .map((e) => BookedServiceItem.fromJson(JsonParser.asMap(e)))
        .toList();

    return SerialModel(
      id: JsonParser.asString(json['_id'] ?? json['id']),
      serialNumber: JsonParser.asInt(json['serialNumber']),
      customerName: JsonParser.asString(json['customerName'], 'কাস্টমার'),
      customerPhone: JsonParser.asString(json['customerPhone']),
      guestCount: JsonParser.asInt(json['guestCount'], 1),
      services: list,
      totalAmount: JsonParser.asDouble(json['totalAmount']),
      estimatedDuration: JsonParser.asInt(json['estimatedDuration']),
      source: JsonParser.asString(json['source'], 'online'),
      status: JsonParser.asString(json['status'], 'waiting'),
      paymentMethod: JsonParser.asString(json['paymentMethod'], 'none'),
      paidAmount: JsonParser.asDouble(json['paidAmount']),
      seatLabel: JsonParser.asString(seatMap['label']),
      barberName: JsonParser.asString(barberMap['name']),
      notes: JsonParser.asString(json['notes']),
    );
  }
}
