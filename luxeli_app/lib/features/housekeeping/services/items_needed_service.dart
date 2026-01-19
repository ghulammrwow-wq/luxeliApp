import 'package:flutter/foundation.dart';
import '../../../core/services/api_client.dart';

class ItemsNeededService {
  final ApiClient _apiClient;

  ItemsNeededService(this._apiClient);

  Future<List<dynamic>> fetchItemsNeeded(String partnerId) async {
    try {
      final endpoint =
          '${_apiClient.config.requestsManagement}?partnerId=$partnerId';
      debugPrint('Fetching Items Needed from: $endpoint');

      final response = await _apiClient.get(endpoint);

      if (response.success && response.data != null) {
        final data = response.data;

        // Handle nested structure: { success: true, data: { requests: [...] } }
        List<dynamic> items = [];
        if (data is Map) {
          if (data.containsKey('data') &&
              data['data'] is Map &&
              data['data']['requests'] is List) {
            items = data['data']['requests'];
          } else if (data['requests'] is List) {
            items = data['requests'];
          } else if (data['data'] is List) {
            items = data['data'];
          }
        } else if (data is List) {
          items = data;
        }

        // Filter valid published items
        return items.where((item) {
          if (item is! Map) return false;
          final status = item['status']?.toString().toLowerCase();
          return status == 'published';
        }).toList();
      }

      return [];
    } catch (e) {
      debugPrint('Failed to fetch items needed: $e');
      rethrow;
    }
  }
}
