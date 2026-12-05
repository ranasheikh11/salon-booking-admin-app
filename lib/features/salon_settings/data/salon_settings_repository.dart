import 'dart:typed_data';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/network_caller.dart';
import '../../../core/network/network_response.dart';
import '../../../core/utils/json_parser.dart';
import 'salon_settings_model.dart';

class SalonSettingsRepository {
  final NetworkCaller _caller;

  SalonSettingsRepository(this._caller);

  Future<NetworkResponse<SalonSettingsModel>> getSalon() {
    return _caller.get<SalonSettingsModel>(
      ApiEndpoints.salon,
      parser: (d) => SalonSettingsModel.fromJson(JsonParser.asMap(d)),
    );
  }

  Future<NetworkResponse<SalonSettingsModel>> updateSalon(Map<String, dynamic> body) {
    return _caller.patch<SalonSettingsModel>(
      ApiEndpoints.salon,
      data: body,
      parser: (d) => SalonSettingsModel.fromJson(JsonParser.asMap(d)),
    );
  }

  Future<NetworkResponse<SalonSettingsModel>> updateStatus(String status, {String breakNote = ''}) {
    return _caller.patch<SalonSettingsModel>(
      ApiEndpoints.salonStatus,
      data: {'status': status, 'breakNote': breakNote},
      parser: (d) => SalonSettingsModel.fromJson(JsonParser.asMap(d)),
    );
  }

  Future<NetworkResponse<Map<String, dynamic>>> uploadPhoto(Uint8List bytes, String name) {
    return _caller.uploadImageBytes<Map<String, dynamic>>(
      bytes,
      name,
      folder: 'salon',
      parser: JsonParser.asMap,
    );
  }

  Future<NetworkResponse<SalonSettingsModel>> addGalleryImage({
    required String url,
    required String publicId,
    String caption = '',
  }) {
    return _caller.post<SalonSettingsModel>(
      ApiEndpoints.salonGallery,
      data: {'url': url, 'publicId': publicId, 'caption': caption},
      parser: (d) => SalonSettingsModel.fromJson(JsonParser.asMap(d)),
    );
  }

  Future<NetworkResponse<SalonSettingsModel>> removeGalleryImage(String publicId) {
    return _caller.delete<SalonSettingsModel>(
      ApiEndpoints.removeGallery(publicId),
      parser: (d) => SalonSettingsModel.fromJson(JsonParser.asMap(d)),
    );
  }
}
