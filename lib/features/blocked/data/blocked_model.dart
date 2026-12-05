import '../../../core/utils/json_parser.dart';

class BlockedContactModel {
  final String id;
  final String phone;
  final String deviceId;
  final String reason;

  const BlockedContactModel({
    required this.id,
    required this.phone,
    required this.deviceId,
    required this.reason,
  });

  factory BlockedContactModel.fromJson(Map<String, dynamic> json) {
    return BlockedContactModel(
      id: JsonParser.asString(json['_id'] ?? json['id']),
      phone: JsonParser.asString(json['phone']),
      deviceId: JsonParser.asString(json['deviceId']),
      reason: JsonParser.asString(json['reason'], 'ভুয়া সিরিয়াল'),
    );
  }
}
