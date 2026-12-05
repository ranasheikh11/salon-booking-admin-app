import '../../../core/utils/json_parser.dart';

class ServiceModel {
  final String id;
  final String name;
  final String category;
  final double price;
  final int durationMinutes;
  final String description;
  final String imageUrl;
  final String imagePublicId;
  final bool isActive;

  const ServiceModel({
    required this.id,
    required this.name,
    this.category = 'চুল',
    this.price = 0,
    this.durationMinutes = 20,
    this.description = '',
    this.imageUrl = '',
    this.imagePublicId = '',
    this.isActive = true,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: JsonParser.asString(json['_id'] ?? json['id']),
      name: JsonParser.asString(json['name'], 'সার্ভিস'),
      category: JsonParser.asString(json['category'], 'চুল'),
      price: JsonParser.asDouble(json['price']),
      durationMinutes: JsonParser.asInt(json['durationMinutes'], 20),
      description: JsonParser.asString(json['description']),
      imageUrl: JsonParser.asString(json['imageUrl']),
      imagePublicId: JsonParser.asString(json['imagePublicId']),
      isActive: JsonParser.asBool(json['isActive'], true),
    );
  }
}
