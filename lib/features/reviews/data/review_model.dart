import '../../../core/utils/json_parser.dart';

class ReviewModel {
  final String id;
  final String customerName;
  final int rating;
  final String comment;
  final String barberName;
  final String serviceName;
  final bool isVisible;

  const ReviewModel({
    required this.id,
    required this.customerName,
    required this.rating,
    required this.comment,
    this.barberName = '',
    this.serviceName = '',
    this.isVisible = true,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final barber = JsonParser.asMap(json['barber']);
    return ReviewModel(
      id: JsonParser.asString(json['_id'] ?? json['id']),
      customerName: JsonParser.asString(json['customerName'], 'কাস্টমার'),
      rating: JsonParser.asInt(json['rating'], 5),
      comment: JsonParser.asString(json['comment']),
      barberName: JsonParser.asString(barber['name']),
      serviceName: JsonParser.asString(json['serviceName']),
      isVisible: JsonParser.asBool(json['isVisible'], true),
    );
  }
}
