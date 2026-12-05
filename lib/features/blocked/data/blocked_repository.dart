import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/network_caller.dart';
import '../../../core/network/network_response.dart';
import '../../../core/utils/json_parser.dart';
import 'blocked_model.dart';

class BlockedRepository {
  final NetworkCaller _caller;
  BlockedRepository(this._caller);

  Future<NetworkResponse<List<BlockedContactModel>>> listBlocked() {
    return _caller.get<List<BlockedContactModel>>(
      ApiEndpoints.blocked,
      parser: (d) => JsonParser.asList(d).map((e) => BlockedContactModel.fromJson(JsonParser.asMap(e))).toList(),
    );
  }

  Future<NetworkResponse<void>> unblock(String id) {
    return _caller.delete<void>(ApiEndpoints.unblockById(id));
  }
}
