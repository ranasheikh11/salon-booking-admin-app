import '../../../core/utils/json_parser.dart';

class SeatModel {
  final String id;
  final int seatNumber;
  final String label;
  final String status;
  final String barberId;
  final String barberName;
  final int currentSerialNumber;

  const SeatModel({
    required this.id,
    required this.seatNumber,
    required this.label,
    this.status = 'available',
    this.barberId = '',
    this.barberName = '',
    this.currentSerialNumber = 0,
  });

  factory SeatModel.fromJson(Map<String, dynamic> json) {
    final barber = JsonParser.asMap(json['assignedBarber']);
    final serial = JsonParser.asMap(json['currentSerial']);
    final numVal = JsonParser.asInt(json['seatNumber'], 1);
    return SeatModel(
      id: JsonParser.asString(json['_id'] ?? json['id']),
      seatNumber: numVal,
      label: JsonParser.asString(json['label'], 'সিট $numVal'),
      status: JsonParser.asString(json['status'], 'available'),
      barberId: JsonParser.asString(barber['_id'] ?? json['assignedBarber']),
      barberName: JsonParser.asString(barber['name']),
      currentSerialNumber: JsonParser.asInt(serial['serialNumber']),
    );
  }
}
