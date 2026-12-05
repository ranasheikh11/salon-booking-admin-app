import '../../../core/utils/json_parser.dart';

class BarberModel {
  final String id;
  final String name;
  final String phone;
  final String specialty;
  final int experienceYears;
  final String bio;
  final String photoUrl;
  final String photoPublicId;
  final String dutyStatus;
  final String seatId;
  final String seatLabel;
  final bool isActive;

  const BarberModel({
    required this.id,
    required this.name,
    this.phone = '',
    this.specialty = '',
    this.experienceYears = 1,
    this.bio = '',
    this.photoUrl = '',
    this.photoPublicId = '',
    this.dutyStatus = 'available',
    this.seatId = '',
    this.seatLabel = '',
    this.isActive = true,
  });

  factory BarberModel.fromJson(Map<String, dynamic> json) {
    final seat = JsonParser.asMap(json['assignedSeat']);
    return BarberModel(
      id: JsonParser.asString(json['_id'] ?? json['id']),
      name: JsonParser.asString(json['name'], 'স্টাইলিস্ট'),
      phone: JsonParser.asString(json['phone']),
      specialty: JsonParser.asString(json['specialty'], 'হেয়ার কাট ও গ্রুমিং'),
      experienceYears: JsonParser.asInt(json['experienceYears'], 1),
      bio: JsonParser.asString(json['bio']),
      photoUrl: JsonParser.asString(json['photoUrl']),
      photoPublicId: JsonParser.asString(json['photoPublicId']),
      dutyStatus: JsonParser.asString(json['dutyStatus'], 'available'),
      seatId: JsonParser.asString(seat['_id'] ?? json['assignedSeat']),
      seatLabel: JsonParser.asString(seat['label']),
      isActive: JsonParser.asBool(json['isActive'], true),
    );
  }
}
