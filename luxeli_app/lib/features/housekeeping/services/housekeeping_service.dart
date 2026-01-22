import '../../../core/services/api_client.dart';
import '../../../core/constants/api_endpoints.dart';
import 'package:flutter/material.dart';

abstract class HousekeepingBaseService {
  Future<ApiResponse> sendRequest(Map<String, dynamic> data);
}

class CustomCleaningService implements HousekeepingBaseService {
  final ApiClient api;
  CustomCleaningService(this.api);
  @override
  Future<ApiResponse> sendRequest(Map<String, dynamic> data) async =>
      api.post(ApiEndpoints.housekeepingRequests, body: data);
}

class QuickRefreshService implements HousekeepingBaseService {
  final ApiClient api;
  QuickRefreshService(this.api);
  @override
  Future<ApiResponse> sendRequest(Map<String, dynamic> data) async =>
      api.post(ApiEndpoints.housekeepingRequests, body: data);
}

class CustomRequestService implements HousekeepingBaseService {
  final ApiClient api;
  CustomRequestService(this.api);
  @override
  Future<ApiResponse> sendRequest(Map<String, dynamic> data) async =>
      api.post(ApiEndpoints.housekeepingRequests, body: data);
}

class HousekeepingServiceFactory {
  final ApiClient api;

  HousekeepingServiceFactory(this.api);

  HousekeepingBaseService getService(String serviceType) {
    debugPrint('HousekeepingServiceFactory: Getting service for $serviceType');
    final type = serviceType.toLowerCase();
    if (type.contains('full')) {
      return CustomCleaningService(api);
    } else if (type.contains('refresh')) {
      return QuickRefreshService(api);
    } else {
      return CustomRequestService(api);
    }
  }
}
