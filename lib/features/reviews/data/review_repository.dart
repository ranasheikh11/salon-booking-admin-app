import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/network_caller.dart';
import '../../../core/network/network_response.dart';
import '../../../core/utils/json_parser.dart';
import 'review_model.dart';

class ReviewRepository {
  final NetworkCaller _caller;

  ReviewRepository(this._caller);

  Future<NetworkResponse<List<ReviewModel>>> listAdminReviews() {
    return _caller.get<List<ReviewModel>>(
      ApiEndpoints.adminReviews,
      parser: (d) => JsonParser.asList(d)
          .map((e) => ReviewModel.fromJson(JsonParser.asMap(e)))
          .toList(),
    );
  }

  Future<NetworkResponse<ReviewModel>> toggleVisibility(String id) {
    return _caller.patch<ReviewModel>(
      ApiEndpoints.toggleReview(id),
      parser: (d) => ReviewModel.fromJson(JsonParser.asMap(d)),
    );
  }

  Future<NetworkResponse<void>> deleteReview(String id) {
    return _caller.delete<void>(ApiEndpoints.deleteReview(id));
  }
}
