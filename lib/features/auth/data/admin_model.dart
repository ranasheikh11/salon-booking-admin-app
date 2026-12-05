import '../../../core/utils/json_parser.dart';

class AdminModel {
  final String id;
  final String name;
  final String email;
  final String role;

  const AdminModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory AdminModel.fromJson(Map<String, dynamic> json) {
    return AdminModel(
      id: JsonParser.asString(json['id'] ?? json['_id']),
      name: JsonParser.asString(json['name'], 'সেলুন অ্যাডমিন'),
      email: JsonParser.asString(json['email']),
      role: JsonParser.asString(json['role'], 'owner'),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
      };
}
