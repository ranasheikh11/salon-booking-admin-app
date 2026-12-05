import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/network_caller.dart';
import '../../../core/network/network_response.dart';
import '../../../core/utils/json_parser.dart';
import 'seat_model.dart';

class SeatRepository {
  final NetworkCaller _caller;

  SeatRepository(this._caller);

  Future<NetworkResponse<List<SeatModel>>> listSeats() {
    return _caller.get<List<SeatModel>>(
      ApiEndpoints.seats,
      parser: (d) => JsonParser.asList(d)
          .map((e) => SeatModel.fromJson(JsonParser.asMap(e)))
          .toList(),
    );
  }

  Future<NetworkResponse<SeatModel>> createSeat(Map<String, dynamic> body) {
    return _caller.post<SeatModel>(
      ApiEndpoints.seats,
      data: body,
      parser: (d) => SeatModel.fromJson(JsonParser.asMap(d)),
    );
  }

  Future<NetworkResponse<SeatModel>> updateSeat(String id, Map<String, dynamic> body) {
    return _caller.patch<SeatModel>(
      ApiEndpoints.seatById(id),
      data: body,
      parser: (d) => SeatModel.fromJson(JsonParser.asMap(d)),
    );
  }

  Future<NetworkResponse<SeatModel>> updateStatus(String id, String status) {
    return _caller.patch<SeatModel>(
      ApiEndpoints.seatStatus(id),
      data: {'status': status},
      parser: (d) => SeatModel.fromJson(JsonParser.asMap(d)),
    );
  }

  Future<NetworkResponse<void>> deleteSeat(String id) {
    return _caller.delete<void>(ApiEndpoints.seatById(id));
  }
}
