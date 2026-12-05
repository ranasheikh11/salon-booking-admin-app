import 'dart:typed_data';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/network_caller.dart';
import '../../../core/network/network_response.dart';
import '../../../core/utils/json_parser.dart';
import 'service_model.dart';

class ServiceRepository {
  final NetworkCaller _caller;

  ServiceRepository(this._caller);

  Future<NetworkResponse<List<ServiceModel>>> listServices() {
    return _caller.get<List<ServiceModel>>(
      ApiEndpoints.services,
      query: {'includeInactive': 'true'},
      parser: (d) => JsonParser.asList(d)
          .map((e) => ServiceModel.fromJson(JsonParser.asMap(e)))
          .toList(),
    );
  }

  Future<NetworkResponse<Map<String, dynamic>>> uploadPhoto(Uint8List bytes, String name) {
    return _caller.uploadImageBytes<Map<String, dynamic>>(
      bytes,
      name,
      folder: 'services',
      parser: JsonParser.asMap,
    );
  }

  Future<NetworkResponse<ServiceModel>> createService(Map<String, dynamic> body) {
    return _caller.post<ServiceModel>(
      ApiEndpoints.services,
      data: body,
      parser: (d) => ServiceModel.fromJson(JsonParser.asMap(d)),
    );
  }

  Future<NetworkResponse<ServiceModel>> updateService(String id, Map<String, dynamic> body) {
    return _caller.patch<ServiceModel>(
      ApiEndpoints.serviceById(id),
      data: body,
      parser: (d) => ServiceModel.fromJson(JsonParser.asMap(d)),
    );
  }

  Future<NetworkResponse<ServiceModel>> toggleService(String id) {
    return _caller.patch<ServiceModel>(
      ApiEndpoints.serviceToggle(id),
      parser: (d) => ServiceModel.fromJson(JsonParser.asMap(d)),
    );
  }

  Future<NetworkResponse<void>> deleteService(String id) {
    return _caller.delete<void>(ApiEndpoints.serviceById(id));
  }
}
