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

  Future<Map<String, dynamic>> createRequest(
    Map<String, dynamic> requestData,
  ) async {
    try {
      final endpoint = _apiClient.config.requestsManagement;
      debugPrint('Creating Request at: $endpoint with data: $requestData');

      final response = await _apiClient.post(endpoint, body: requestData);

      if (response.success) {
        return response.data;
      } else {
        throw Exception(response.error ?? 'Failed to create request');
      }
    } catch (e) {
      debugPrint('Failed to create request: $e');
      rethrow;
    }
  }

  Future<List<dynamic>> fetchRequests() async {
    try {
      final endpoint = _apiClient.config.requestsManagement;
      debugPrint('Fetching Requests list from: $endpoint');

      final response = await _apiClient.get(endpoint);

      if (response.success && response.data != null) {
        final data = response.data;
        if (data is Map && data['requests'] is List) {
          return data['requests'];
        } else if (data is List) {
          return data;
        }
        if (data is Map && data['data'] is List) return data['data'];

        return [];
      }
      return [];
    } catch (e) {
      debugPrint('Failed to fetch requests: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> fetchRequestDetails(String id) async {
    try {
      final endpoint = '${_apiClient.config.requestsManagement}/$id';
      debugPrint('Fetching Request Details from: $endpoint');

      final response = await _apiClient.get(endpoint);

      if (response.success) {
        return response.data;
      } else {
        throw Exception(response.error ?? 'Failed to fetch request details');
      }
    } catch (e) {
      debugPrint('Failed to fetch request details: $e');
      rethrow;
    }
  }

  Future<void> updateRequestStatus(String id, String status) async {
    try {
      final endpoint = '${_apiClient.config.requestsManagement}/$id/status';
      debugPrint('Updating Request Status at: $endpoint to $status');

      final response = await _apiClient.patch(
        endpoint,
        body: {'status': status},
      );

      if (!response.success) {
        throw Exception(response.error ?? 'Failed to update status');
      }
    } catch (e) {
      debugPrint('Failed to update status: $e');
      rethrow;
    }
  }
}
