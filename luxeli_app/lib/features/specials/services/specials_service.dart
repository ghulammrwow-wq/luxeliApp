import 'package:luxeli_app/core/services/api_client.dart';
import 'package:luxeli_app/core/constants/api_endpoints.dart';
import 'package:luxeli_app/features/specials/models/special_request_model.dart';
import 'package:flutter/foundation.dart';

class SpecialsService {
  final ApiClient api;

  SpecialsService(this.api);

  Future<ApiResponse> submitRequest({
    required String title,
    required String description,
    String? partnerId,
  }) async {
    final payload = {
      'title': title,
      'description': description,
      'status': 'new',
    };
    if (partnerId != null) {
      payload['partnerId'] = partnerId;
    }
    return api.post(ApiEndpoints.customizedServiceRequests, body: payload);
  }

  Future<List<SpecialRequestModel>> fetchRequests({String? partnerId}) async {
    try {
      String url = ApiEndpoints.customizedServiceRequests;
      if (partnerId != null) {
        url = '$url?partnerId=$partnerId';
      }

      final response = await api.get(url);
      if (response.success && response.data != null) {
        final data = response.data;
        List<dynamic> list = [];

        if (data is Map) {
          if (data['data'] is List) {
            list = data['data'];
          } else if (data['data'] is Map) {
            list =
                data['data']['requests'] ??
                data['data']['data'] ??
                data['data']['services'] ??
                [];
          } else if (data['requests'] is List) {
            list = data['requests'];
          } else if (data['services'] is List) {
            list = data['services'];
          } else if (data['data'] is Map && data['data']['requests'] is List) {
            list = data['data']['requests'];
          }
        } else if (data is List) {
          list = data;
        }

        return list.map((json) => SpecialRequestModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      debugPrint('SpecialsService: Error fetching requests: $e');
      rethrow;
    }
  }
}
