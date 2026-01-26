import 'package:luxeli_app/core/services/api_client.dart';
import 'package:luxeli_app/core/constants/api_endpoints.dart';

class ActivityService {
  final ApiClient _apiClient;

  ActivityService(this._apiClient);

  Future<List<dynamic>> fetchActivityRequests(String partnerId) async {
    final response = await _apiClient.get(
      '${ApiEndpoints.activityRequests}?partnerId=$partnerId',
    );

    if (response.error != null) {
      throw Exception(response.error);
    }

    final data = response.data;

    List<dynamic> list = [];
    if (data is Map) {
      if (data['data'] is List) {
        list = data['data'];
      } else if (data['data'] is Map) {
        list =
            data['data']['activities'] ??
            data['data']['requests'] ??
            data['data']['data'] ??
            [];
      } else if (data['activities'] is List) {
        list = data['activities'];
      } else if (data['requests'] is List) {
        list = data['requests'];
      }
    } else if (data is List) {
      list = data;
    }

    return list;
  }
}
