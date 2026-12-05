import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/network_caller.dart';
import '../../../core/network/network_response.dart';
import '../../../core/utils/json_parser.dart';
import 'daily_summary_model.dart';
import 'serial_model.dart';

class SerialRepository {
  final NetworkCaller _caller;

  SerialRepository(this._caller);

  Future<NetworkResponse<List<SerialModel>>> listSerials({String? status}) {
    final query = <String, dynamic>{};
    if (status != null && status.isNotEmpty) query['status'] = status;
    return _caller.get<List<SerialModel>>(
      ApiEndpoints.serials,
      query: query.isEmpty ? null : query,
      parser: (d) => JsonParser.asList(d)
          .map((e) => SerialModel.fromJson(JsonParser.asMap(e)))
          .toList(),
    );
  }

  Future<NetworkResponse<DailySummaryModel>> getSummary() {
    return _caller.get<DailySummaryModel>(
      ApiEndpoints.serialSummary,
      parser: (d) => DailySummaryModel.fromJson(JsonParser.asMap(d)),
    );
  }

  Future<NetworkResponse<SerialModel>> addWalkIn({
    required String customerName,
    String customerPhone = '',
    int guestCount = 1,
    required List<String> serviceIds,
    String notes = '',
  }) {
    return _caller.post<SerialModel>(
      ApiEndpoints.walkInSerial,
      data: {
        'customerName': customerName.trim(),
        'customerPhone': customerPhone.trim(),
        'guestCount': guestCount,
        'serviceIds': serviceIds,
        'notes': notes.trim(),
      },
      parser: (d) => SerialModel.fromJson(JsonParser.asMap(d)),
    );
  }

  Future<NetworkResponse<SerialModel>> updateStatus({
    required String serialId,
    required String status,
    String? assignedSeat,
    String? assignedBarber,
    String? paymentMethod,
    double? paidAmount,
  }) {
    final body = <String, dynamic>{'status': status};
    if (assignedSeat != null) body['assignedSeat'] = assignedSeat;
    if (assignedBarber != null) body['assignedBarber'] = assignedBarber;
    if (paymentMethod != null) body['paymentMethod'] = paymentMethod;
    if (paidAmount != null) body['paidAmount'] = paidAmount;

    return _caller.patch<SerialModel>(
      ApiEndpoints.serialStatus(serialId),
      data: body,
      parser: (d) => SerialModel.fromJson(JsonParser.asMap(d)),
    );
  }

  Future<NetworkResponse<void>> resetDay() {
    return _caller.post<void>(ApiEndpoints.resetDay);
  }

  Future<NetworkResponse<void>> blockFromSerial(String serialId) {
    return _caller.post<void>(ApiEndpoints.blockFromSerial(serialId), data: {});
  }
}
