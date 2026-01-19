import 'package:flutter/material.dart';
import 'package:luxeli_app/features/housekeeping/models/housekeeping_model.dart';
import 'package:dio/dio.dart';
import 'package:luxeli_app/core/constants/api_endpoints.dart';

class HousekeepingProvider with ChangeNotifier {
  final List<HousekeepingRequest> _requests = [];
  final Dio _dio = Dio();
  bool _isLoading = false;
  String? _error;
  bool _isInitialized = false;
  String? _accessToken;

  String? _filterStatus;
  DateTime? _filterDate;

  // Getters
  List<HousekeepingRequest> get requests => _requests;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isInitialized => _isInitialized;
  String? get filterStatus => _filterStatus;
  DateTime? get filterDate => _filterDate;

  void setAccessToken(String? token) {
    _accessToken = token;
  }

  void resetInitialization() {
    _isInitialized = false;
    notifyListeners();
  }

  Future<void> fetchRequests({
    String? roomId,
    String? partnerId,
    bool forceRefresh = false,
  }) async {
    if (_isInitialized && _error == null && !forceRefresh) return;

    // Do not set isLoading to true if it's a forced refresh after an action
    // to avoid flickering or if we want to show a specific loading state elsewhere.
    // However, if called directly, we might want to show loading.
    // For this flow, we control isLoading in the wrapper method (addItemsNeededRequest),
    // so we can optimistically keep it true there or let this method handle it.
    // A safe approach for general usage:
    if (!forceRefresh) {
      _isLoading = true;
      notifyListeners();
    }
    // If forceRefresh is true, we assume the caller is handling valid "loading" UI
    // or we are just silently updating. But since this is a provider pattern,
    // let's stick to standard behavior unless we want silent update.
    // Let's keep it simple: always loading state update unless strictly needed otherwise.
    // Actually, for "Send Request" flow, the UI shows a loader based on provider.isLoading.
    // So we should be careful not to toggle it off prematurely.

    // Better approach:
    // If forceRefresh, we might already be "loading".
    // Let's just set error null.
    _error = null;
    // We only notify if we are changing state start.
    if (!_isLoading) {
      _isLoading = true;
      notifyListeners();
    }

    try {
      final headers = _accessToken != null
          ? {'Authorization': 'Bearer $_accessToken'}
          : null;

      // 1. Fetch Existing Housekeeping Requests
      final response1 = await _dio.get(
        ApiEndpoints.housekeepingRequests,
        queryParameters: {
          if (roomId != null) 'roomId': roomId,
          if (partnerId != null) 'partnerId': partnerId,
        },
        options: Options(headers: headers),
      );

      // 2. Fetch New Items Needed Requests
      final response2 = await _dio.get(
        ApiEndpoints.requestsManagement,
        queryParameters: {if (partnerId != null) 'partnerId': partnerId},
        options: Options(headers: headers),
      );

      _requests.clear();

      // Process Response 1
      if (response1.statusCode == 200) {
        final List<dynamic> data = response1.data['data'] ?? [];
        _requests.addAll(
          data.map((json) => HousekeepingRequest.fromJson(json)).toList(),
        );
      }

      // Process Response 2 (New API)
      if (response2.statusCode == 200) {
        final data = response2.data;
        List<dynamic> itemsData = [];
        if (data is Map && data['requests'] is List) {
          itemsData = data['requests'];
        } else if (data['data'] is List) {
          // Handle potential nested structure
          itemsData = data['data'];
        }

        final newRequests = itemsData.map((json) {
          // Adapt new API structure to HousekeepingRequest model
          // Map 'deliveryDetails' to 'notes' string for display
          String detailsStr = '';
          if (json['deliveryDetails'] != null) {
            final dd = json['deliveryDetails'];
            detailsStr =
                'Delivery: ${dd['address'] ?? ''}, ${dd['preferredTime'] ?? ''}';
          }

          return HousekeepingRequest(
            id: json['_id'] ?? '',
            serviceType: 'Items needed', // Distinct type
            requestTime: json['createdAt'] != null
                ? DateTime.parse(json['createdAt'])
                : DateTime.now(),
            status: json['status'] ?? 'pending',
            notes: detailsStr.isNotEmpty
                ? detailsStr
                : (json['description'] ?? ''),
            // You might need to map items if HousekeepingRequest supports it generically
            // HousekeepingRequest constructor has 'items', map it:
            items: json['items'] != null
                ? Map<String, int>.fromIterable(
                    json['items'],
                    key: (item) => item['id'] ?? item['_id'] ?? 'unknown',
                    value: (item) => item['quantity'] ?? 1,
                  )
                : null,
          );
        }).toList();

        _requests.addAll(newRequests);
      }

      // Sort merged list by date (newest first)
      _requests.sort((a, b) => b.requestTime.compareTo(a.requestTime));

      _isInitialized = true;
    } catch (e) {
      _error = e.toString();
    } finally {
      // Always stop loading
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addRequest(HousekeepingRequest request) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _dio.post(
        ApiEndpoints.housekeepingRequests,
        data: request.toJson(),
        options: Options(
          headers: _accessToken != null
              ? {'Authorization': 'Bearer $_accessToken'}
              : null,
        ),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        _requests.insert(0, request); // Optimistic update
      } else {
        throw Exception('Failed to add request');
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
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
      final response = await _dio.post(
        ApiEndpoints.requestsManagement,
        data: payload,
        options: Options(
          headers: _accessToken != null
              ? {'Authorization': 'Bearer $_accessToken'}
              : null,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Fetch to refresh properly since structure is complex to map optimistically without response ID.
        // pass forceRefresh: true to ensure it actually hits the API.
        await fetchRequests(forceRefresh: true);
      } else {
        throw Exception('Failed to add items request: ${response.data}');
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
    // No finally block here because fetchRequests handles isLoading=false in its finally block.
    // If we add one here, we might double-notify or conflict.
    // However, if fetchRequests throws, we need to ensure isLoading is false.
    // Actually, fetchRequests wraps in try-catch-finally, so it shouldn't throw out unless we rethrow inside it (we don't catch inside fetchRequests? oh we do).
    // Wait, fetchRequests catches its own errors.
    // But if fetchRequests fails, we still want the UI to know "add request" succeeded?
    // Ideally, addRequest success is what matters. Refreshing list failure is secondary.
    // But if fetchRequests catches errors, this function finishes normally.
    // So the UI sees isLoading false.
  }

  Future<void> updateRequestStatus(
    HousekeepingRequest request,
    String status,
  ) async {
    _isLoading = true;
    notifyListeners();

    try {
      final headers = _accessToken != null
          ? {'Authorization': 'Bearer $_accessToken'}
          : null;

      if (request.serviceType == 'Items needed') {
        // Use New API
        final endpoint =
            '${ApiEndpoints.requestsManagement}/${request.id}/status';
        final response = await _dio.patch(
          endpoint,
          data: {'status': status},
          options: Options(headers: headers),
        );

        if (response.statusCode != 200) {
          throw Exception('Failed to update status');
        }
      } else {
        // Use Legacy API (Assuming standard REST or ignoring if not implemented)
        // For now, just throwing/skipping if legacy doesn't support it, but implementing for target flow
      }

      // Refresh list to show new status
      await fetchRequests();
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
}
