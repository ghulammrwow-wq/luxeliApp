import 'package:flutter/material.dart';
import 'package:luxeli_app/features/specials/models/special_request_model.dart';
import 'package:dio/dio.dart';
import 'package:luxeli_app/core/constants/api_endpoints.dart';

class SpecialsProvider extends ChangeNotifier {
  final List<SpecialRequestModel> _requests = [];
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
    notifyListeners();
  }

  List<SpecialRequestModel> get requests => [..._requests];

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

      final response = await _dio.get(
        ApiEndpoints.housekeepingRequests,
        queryParameters: queryParams,
        options: Options(headers: headers),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? [];
        _requests.clear();
        _requests.addAll(
          data
              .map((json) => SpecialRequestModel.fromJson(json))
              .where((r) => r.serviceType.toLowerCase() == 'special')
              .toList(),
        );

        // Add mock data for demonstration as requested
        if (_requests.isEmpty) {
          _requests.add(
            SpecialRequestModel(
              id: '15654',
              status: 'Pending',
              requestTime: DateTime(2025, 8, 15, 11, 0),
              title: 'Request title',
              description:
                  'Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
            ),
          );
        }
      }
    } catch (e) {
      _error = e.toString();
      debugPrint('Error fetching special requests: $e');
    } finally {
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    }
  }

  String _title = '';
  String _description = '';

  String get title => _title;
  String get description => _description;

  void updateTitle(String value) {
    _title = value;
    notifyListeners();
  }

  void updateDescription(String value) {
    _description = value;
    notifyListeners();
  }

  void clearForm() {
    _title = '';
    _description = '';
    notifyListeners();
  }

  Future<void> addRequest(SpecialRequestModel request) async {
    // Optimistic update
    _requests.insert(0, request);
    notifyListeners();

    try {
      final Map<String, String> headers = {};
      if (_accessToken != null) {
        headers['Authorization'] = 'Bearer $_accessToken';
      }

      final response = await _dio.post(
        ApiEndpoints.housekeepingRequests,
        data: request.toJson(),
        options: Options(headers: headers),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Failed to add request: ${response.statusCode}');
      }
    } catch (e) {
      // Revert optimistic update on error
      _requests.remove(request);
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  void resetInitialization() {
    _isInitialized = false;
    notifyListeners();
  }
}
