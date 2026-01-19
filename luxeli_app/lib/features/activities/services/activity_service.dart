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

    if (data['data'] is List) {
      return data['data'];
    } else if (data['data'] != null && data['data']['activities'] is List) {
      return data['data']['activities'];
    }

    return [];
  }
}
