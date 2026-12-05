import 'dart:typed_data';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/network_caller.dart';
import '../../../core/network/network_response.dart';
import '../../../core/utils/json_parser.dart';
import 'barber_model.dart';

class BarberRepository {
  final NetworkCaller _caller;

  BarberRepository(this._caller);

  Future<NetworkResponse<List<BarberModel>>> listBarbers() {
    return _caller.get<List<BarberModel>>(
      ApiEndpoints.barbers,
      query: {'includeInactive': 'true'},
      parser: (d) => JsonParser.asList(d)
          .map((e) => BarberModel.fromJson(JsonParser.asMap(e)))
          .toList(),
    );
  }

  Future<NetworkResponse<Map<String, dynamic>>> uploadPhoto(Uint8List bytes, String name) {
    return _caller.uploadImageBytes<Map<String, dynamic>>(
      bytes,
      name,
      folder: 'barbers',
      parser: JsonParser.asMap,
    );
  }

  Future<NetworkResponse<BarberModel>> createBarber(Map<String, dynamic> body) {
    return _caller.post<BarberModel>(
      ApiEndpoints.barbers,
      data: body,
      parser: (d) => BarberModel.fromJson(JsonParser.asMap(d)),
    );
  }

  Future<NetworkResponse<BarberModel>> updateBarber(String id, Map<String, dynamic> body) {
    return _caller.patch<BarberModel>(
      ApiEndpoints.barberById(id),
      data: body,
      parser: (d) => BarberModel.fromJson(JsonParser.asMap(d)),
    );
  }

  Future<NetworkResponse<BarberModel>> updateDutyStatus(String id, String dutyStatus) {
    return _caller.patch<BarberModel>(
      ApiEndpoints.barberDuty(id),
      data: {'dutyStatus': dutyStatus},
      parser: (d) => BarberModel.fromJson(JsonParser.asMap(d)),
    );
  }

  Future<NetworkResponse<void>> deleteBarber(String id) {
    return _caller.delete<void>(ApiEndpoints.barberById(id));
  }
}
