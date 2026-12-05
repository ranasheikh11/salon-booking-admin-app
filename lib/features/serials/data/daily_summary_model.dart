import '../../../core/utils/json_parser.dart';

class DailySummaryModel {
  final int totalSerials;
  final int onlineCount;
  final int walkInCount;
  final int waitingCount;
  final int inSeatCount;
  final int completedCount;
  final int cancelledCount;
  final double totalRevenue;
  final double cashRevenue;
  final double bkashRevenue;
  final double nagadRevenue;

  const DailySummaryModel({
    this.totalSerials = 0,
    this.onlineCount = 0,
    this.walkInCount = 0,
    this.waitingCount = 0,
    this.inSeatCount = 0,
    this.completedCount = 0,
    this.cancelledCount = 0,
    this.totalRevenue = 0,
    this.cashRevenue = 0,
    this.bkashRevenue = 0,
    this.nagadRevenue = 0,
  });

  factory DailySummaryModel.fromJson(Map<String, dynamic> json) {
    final byMethod = JsonParser.asMap(json['revenueByMethod']);
    return DailySummaryModel(
      totalSerials: JsonParser.asInt(json['totalSerials']),
      onlineCount: JsonParser.asInt(json['onlineCount']),
      walkInCount: JsonParser.asInt(json['walkInCount']),
      waitingCount: JsonParser.asInt(json['waitingCount']),
      inSeatCount: JsonParser.asInt(json['inSeatCount']),
      completedCount: JsonParser.asInt(json['completedCount']),
      cancelledCount: JsonParser.asInt(json['cancelledCount']),
      totalRevenue: JsonParser.asDouble(json['totalRevenue']),
      cashRevenue: JsonParser.asDouble(byMethod['cash']),
      bkashRevenue: JsonParser.asDouble(byMethod['bkash']),
      nagadRevenue: JsonParser.asDouble(byMethod['nagad']),
    );
  }
}
