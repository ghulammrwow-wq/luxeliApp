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
  Future<ApiResponse> sendRequest(Map<String, dynamic> data) async => api.post(
    ApiEndpoints.housekeepingRequests,
    body: {...data, 'type': 'custom cleaning', 'cleaningType': 'full room'},
  );
}

class QuickRefreshService implements HousekeepingBaseService {
  final ApiClient api;
  QuickRefreshService(this.api);
  @override
  Future<ApiResponse> sendRequest(Map<String, dynamic> data) async => api.post(
    ApiEndpoints.housekeepingRequests,
    body: {...data, 'type': 'custom cleaning', 'cleaningType': 'quick refresh'},
  );
}

class CustomRequestService implements HousekeepingBaseService {
  final ApiClient api;
  CustomRequestService(this.api);
  @override
  Future<ApiResponse> sendRequest(Map<String, dynamic> data) async => api.post(
    ApiEndpoints.housekeepingRequests,
    body: {...data, 'type': 'custom cleaning', 'cleaningType': 'custom'},
  );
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
