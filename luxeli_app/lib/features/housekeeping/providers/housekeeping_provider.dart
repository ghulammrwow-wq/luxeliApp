import 'package:flutter/material.dart';
import 'package:luxeli_app/features/housekeeping/models/housekeeping_model.dart';
import 'package:luxeli_app/core/constants/api_endpoints.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/api_client.dart';
import '../../../core/constants/app_config.dart';
import 'package:luxeli_app/features/housekeeping/services/housekeeping_service.dart';

class HousekeepingProvider with ChangeNotifier {
  final List<HousekeepingRequest> _requests = [];
  final ApiClient _apiClient;
  final HousekeepingServiceFactory _serviceFactory;
  bool _isLoading = false;
  String? _error;
  bool _isInitialized = false;

  String? _filterStatus;
  DateTime? _filterDate;
  bool _isRequestInfoExpanded = true;
  bool _isServiceDetailsExpanded = true;

  HousekeepingProvider(AppConfig config) : this._(ApiClient(config));

  HousekeepingProvider._(this._apiClient)
    : _serviceFactory = HousekeepingServiceFactory(_apiClient);

  // Getters
  List<HousekeepingRequest> get requests => _requests;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isInitialized => _isInitialized;
  String? get filterStatus => _filterStatus;
  DateTime? get filterDate => _filterDate;
  bool get isRequestInfoExpanded => _isRequestInfoExpanded;
  bool get isServiceDetailsExpanded => _isServiceDetailsExpanded;

  void setAccessToken(String? token) {
    if (token != null) {
      _apiClient.setAuthToken(token);
    }
  }

  void resetInitialization() {
    _isInitialized = false;
    notifyListeners();
  }

  Future<void> addRequest(HousekeepingRequest request) async {
    _isLoading = true;
    notifyListeners();
    try {
      final type = request.serviceType.toLowerCase();

      ApiResponse resp;
      if (type == 'laundry') {
        resp = await _apiClient.post(
          ApiEndpoints.laundryRequests,
          body: request.toJson(),
        );
      } else if (type == 'special' || type == 'customized') {
        resp = await _apiClient.post(
          ApiEndpoints.customizedServiceRequests,
          body: request.toJson(),
        );
      } else if (type == 'items needed') {
        resp = await _apiClient.post(
          ApiEndpoints.requestsManagement,
          body: request.toJson(),
        );
      } else {
        // Use the new service layer for cleaning requests
        final service = _serviceFactory.getService(request.serviceType);
        resp = await service.sendRequest(request.toJson());
      }

      if (!resp.success) throw Exception(resp.error ?? 'Failed to add request');
      await fetchRequests(forceRefresh: true);
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addItemsNeededRequest(Map<String, dynamic> payload) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final resp = await _apiClient.post(
        ApiEndpoints.requestsManagement,
        body: payload,
      );
      if (!resp.success) {
        throw Exception(resp.error ?? 'Failed to add items request');
      }
      await fetchRequests(forceRefresh: true);
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchRequests({
    String? roomId,
    String? partnerId,
    bool forceRefresh = false,
  }) async {
    if (_isInitialized && _error == null && !forceRefresh) return;

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token != null) {
      _apiClient.setAuthToken(token);
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    _requests.clear();

    try {
      // 1. My Housekeeping Requests
      final resp1 = await _apiClient.get(ApiEndpoints.myHousekeepingRequests);
      if (resp1.success && resp1.data != null) {
        final data = resp1.data;
        List<dynamic> list = [];
        if (data is Map) {
          if (data['data'] is Map && data['data']['requests'] is List) {
            list = data['data']['requests'];
          } else if (data['data'] is List) {
            list = data['data'];
          } else {
            list = data['requests'] ?? [];
          }
        } else if (data is List) {
          list = data;
        }
        _requests.addAll(
          list.map((json) => HousekeepingRequest.fromJson(json)),
        );
      }

      // 2. Items needed (Requests Management)
      final resp2 = await _apiClient.get(ApiEndpoints.requestsManagement);
      if (resp2.success && resp2.data != null) {
        final data = resp2.data;
        List<dynamic> itemsData = [];
        if (data is Map) {
          if (data['data'] is Map) {
            itemsData = data['data']['requests'] ?? data['data']['data'] ?? [];
          } else if (data['requests'] is List) {
            itemsData = data['requests'];
          } else if (data['data'] is List) {
            itemsData = data['data'];
          }
        } else if (data is List) {
          itemsData = data;
        }

        final newRequests = itemsData.map((json) {
          String detailsStr = '';
          if (json['deliveryDetails'] != null) {
            final dd = json['deliveryDetails'];
            detailsStr =
                'Delivery: ${dd['address'] ?? ''}, ${dd['preferredTime'] ?? ''}';
          }

          return HousekeepingRequest(
            id: json['_id'] ?? '',
            serviceType: 'Items needed',
            requestTime: json['createdAt'] != null
                ? DateTime.parse(json['createdAt'])
                : DateTime.now(),
            status: json['status'] ?? 'pending',
            notes: detailsStr.isNotEmpty
                ? detailsStr
                : (json['description'] ?? ''),
            items: json['items'] != null
                ? {
                    for (var item in json['items'])
                      item['id'] ?? item['_id'] ?? 'unknown':
                          item['quantity'] ?? 1,
                  }
                : null,
          );
        }).toList();
        _requests.addAll(newRequests);
      }

      // 3 & 4. Laundry & Customized
      final requestEndpoints = [
        ApiEndpoints.laundryRequests,
        ApiEndpoints.customizedServiceRequests,
      ];
      for (var ep in requestEndpoints) {
        final resp = await _apiClient.get(ep);
        if (resp.success && resp.data != null) {
          final data = resp.data;
          List<dynamic> list = [];
          if (data is Map) {
            if (data['data'] is List) {
              list = data['data'];
            } else if (data['data'] is Map &&
                data['data']['requests'] is List) {
              list = data['data']['requests'];
            } else if (data['requests'] is List) {
              list = data['requests'];
            } else if (data['data'] is Map && data['data']['data'] is List) {
              list = data['data']['data'];
            }
          } else if (data is List) {
            list = data;
          }
          _requests.addAll(
            list.map((json) => HousekeepingRequest.fromJson(json)),
          );
        }
      }

      _requests.sort((a, b) => b.requestTime.compareTo(a.requestTime));
      _isInitialized = true;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateRequestStatus(
    HousekeepingRequest request,
    String status,
  ) async {
    _isLoading = true;
    notifyListeners();

    try {
      if (request.serviceType == 'Items needed') {
        final endpoint =
            '${ApiEndpoints.requestsManagement}/${request.id}/status';
        final resp = await _apiClient.patch(endpoint, body: {'status': status});
        if (!resp.success) {
          throw Exception(resp.error ?? 'Failed to update status');
        }
      } else {
        // Handle other request status updates if needed
      }

      await fetchRequests(forceRefresh: true);
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setFilters(String? status, DateTime? date) {
    _filterStatus = status;
    _filterDate = date;
    notifyListeners();
  }

  void clearFilters() {
    _filterStatus = null;
    _filterDate = null;
    notifyListeners();
  }

  void toggleRequestInfo() {
    _isRequestInfoExpanded = !_isRequestInfoExpanded;
    notifyListeners();
  }

  void toggleServiceDetails() {
    _isServiceDetailsExpanded = !_isServiceDetailsExpanded;
    notifyListeners();
  }
}
