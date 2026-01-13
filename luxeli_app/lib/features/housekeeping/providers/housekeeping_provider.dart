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

  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isInitialized => _isInitialized;
  String? get accessToken => _accessToken;

  void setAccessToken(String? token) {
    _accessToken = token;
    debugPrint(
      'HousekeepingProvider: Access token updated (Status: ${token != null ? "RECEIVED (len: ${token.length})" : "NULL"})',
    );
  }

  List<HousekeepingRequest> get requests => [..._requests];

  Future<void> fetchRequests({String? roomId, String? partnerId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final Map<String, dynamic> queryParams = {};
      if (roomId != null) queryParams['roomId'] = roomId;
      if (partnerId != null) queryParams['partnerId'] = partnerId;

      final Map<String, String> headers = {};
      if (_accessToken != null) {
        headers['Authorization'] = 'Bearer $_accessToken';
      }

      debugPrint('Fetching requests with params: $queryParams');
      final response = await _dio.get(
        ApiEndpoints.housekeepingRequests,
        queryParameters: queryParams,
        options: Options(headers: headers),
      );

      // LOGGING RAW RESPONSE TO FIND TOKEN
      debugPrint('📡 RAW API RESPONSE (Housekeeping Requests):');
      debugPrint('   Status: ${response.statusCode}');
      debugPrint('   Body:   ${response.data}');

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? [];
        _requests.clear();
        _requests.addAll(
          data.map((json) => HousekeepingRequest.fromJson(json)).toList(),
        );
        debugPrint('Fetched ${_requests.length} requests');
      }
    } catch (e) {
      _error = e.toString();
      debugPrint('Error fetching requests: $e');
    } finally {
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    }
  }

  void resetInitialization() {
    _isInitialized = false;
    notifyListeners();
  }

  Future<void> addRequest(HousekeepingRequest request) async {
    // Client-side guard: check if a pending request for this room already exists locally
    final hasPending = _requests.any(
      (r) =>
          r.roomId == request.roomId &&
          (r.status.toLowerCase() == 'pending' ||
              r.status.toLowerCase() == 'new'),
    );

    if (hasPending) {
      _error = 'A request is already pending for this room.';
      notifyListeners();
      throw Exception(_error);
    }

    // Optimistic update
    _requests.insert(0, request);
    notifyListeners();

    try {
      final Map<String, String> headers = {};
      if (_accessToken != null) {
        headers['Authorization'] = 'Bearer $_accessToken';
      }

      debugPrint('POSTing to: ${ApiEndpoints.housekeepingRequests}');
      final response = await _dio.post(
        ApiEndpoints.housekeepingRequests,
        data: request.toJson(),
        options: Options(headers: headers),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        debugPrint('Request added successfully');
      } else {
        throw Exception('Failed to add request: ${response.statusCode}');
      }
    } catch (e) {
      // Revert optimistic update on failure
      _requests.removeWhere((r) => r.id == request.id);

      if (e is DioException) {
        final responseData = e.response?.data;
        if (responseData is Map && responseData['error'] != null) {
          final String errorMsg = responseData['error'].toString();
          if (errorMsg.contains('duplicate key error') &&
              errorMsg.contains('requestStatus_1')) {
            _error = 'A request is already pending for this room.';
          } else {
            _error = 'Server error: ${responseData['message'] ?? errorMsg}';
          }
        } else {
          _error = 'Connection error: ${e.message}';
        }
        debugPrint('Dio Error: ${_error}');
      } else {
        _error = e.toString();
        debugPrint('Error: $e');
      }

      notifyListeners(); // Notify to show error/revert
      rethrow; // Re-throw to let UI handle it if needed
    }
  }

  void updateRequestStatus(String requestId, String newStatus) {
    final index = _requests.indexWhere((req) => req.id == requestId);
    if (index != -1) {
      _requests[index] = _requests[index].copyWith(status: newStatus);
      notifyListeners();
    }
  }

  String? _filterStatus;
  DateTime? _filterDate;

  String? get filterStatus => _filterStatus;
  DateTime? get filterDate => _filterDate;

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
