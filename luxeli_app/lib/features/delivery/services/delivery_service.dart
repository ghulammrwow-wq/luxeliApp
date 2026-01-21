import 'package:flutter/foundation.dart';
import '../../../core/services/api_client.dart';
import '../../../core/constants/api_endpoints.dart';

class DeliveryService {
  final ApiClient _apiClient;

  DeliveryService(this._apiClient);

  Future<List<dynamic>> fetchDeliveryRequests(String partnerId) async {
    try {
      final endpoint =
          '${ApiEndpoints.inRoomDeliveryRequests}?partnerId=$partnerId';
      debugPrint('Fetching Delivery Requests from: $endpoint');

      final response = await _apiClient.get(endpoint);

      if (response.success && response.data != null) {
        final data = response.data;

        // Handle nested structure similar to ItemsNeededService
        if (data is Map) {
          if (data.containsKey('data') &&
              data['data'] is Map &&
              data['data']['restaurants'] is List) {
            return data['data']['restaurants'];
          } else if (data['restaurants'] is List) {
            return data['restaurants'];
          } else if (data.containsKey('data') &&
              data['data'] is Map &&
              data['data']['requests'] is List) {
            return data['data']['requests'];
          } else if (data['requests'] is List) {
            return data['requests'];
          } else if (data['data'] is List) {
            return data['data'];
          }
        } else if (data is List) {
          return data;
        }

        return [];
      }

      return [];
    } catch (e) {
      debugPrint('Failed to fetch delivery requests: $e');
      rethrow;
    }
  }
}
