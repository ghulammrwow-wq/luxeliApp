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

  Future<void> fetchRequests({String? roomId, String? partnerId}) async {
    if (_isInitialized && _error == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _dio.get(
        ApiEndpoints.housekeepingRequests,
        queryParameters: {
          if (roomId != null) 'roomId': roomId,
          if (partnerId != null) 'partnerId': partnerId,
        },
        options: Options(
          headers: _accessToken != null
              ? {'Authorization': 'Bearer $_accessToken'}
              : null,
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? [];
        _requests.clear();
        _requests.addAll(
          data.map((json) => HousekeepingRequest.fromJson(json)).toList(),
        );
        _isInitialized = true;
      } else {
        _error = 'Failed to load requests';
      }
    } catch (e) {
      _error = e.toString();
    } finally {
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
