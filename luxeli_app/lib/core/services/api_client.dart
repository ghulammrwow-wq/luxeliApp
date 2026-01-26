import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../constants/app_config.dart';

/// HTTP client service for making API requests
class ApiClient {
  final AppConfig config;
  String? _authToken;

  ApiClient(this.config);

  /// Set authentication token for API requests
  void setAuthToken(String token) {
    _authToken = token;
  }

  /// Get current auth token
  String? getAuthToken() => _authToken;

  /// Clear authentication token
  void clearAuthToken() {
    _authToken = null;
  }

  /// Get common headers for API requests
  Map<String, String> _getHeaders({Map<String, String>? additionalHeaders}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (_authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }

    // Add partner_id if provided in additionalHeaders or if we want to force it
    // Some backends expect it in headers

    if (additionalHeaders != null) {
      headers.addAll(additionalHeaders);
    }

    return headers;
  }

  /// Build full URL from endpoint
  String _buildUrl(String endpoint) {
    if (endpoint.startsWith('http')) {
      return endpoint;
    }
    return '${config.apiUrl}$endpoint';
  }

  /// GET request
  Future<ApiResponse> get(
    String endpoint, {
    Map<String, String>? headers,
  }) async {
    try {
      debugPrint(
        'ApiClient: Fetching with stored token (relying on JWT for IDs)',
      );

      final url = Uri.parse(_buildUrl(endpoint));
      final requestHeaders = _getHeaders(additionalHeaders: headers);

      debugPrint('GET Request: $url');
      debugPrint('GET Headers: $requestHeaders');

      final response = await http
          .get(url, headers: requestHeaders)
          .timeout(const Duration(seconds: 10));

      return _handleResponse(response);
    } catch (e) {
      debugPrint('GET request failed: $e');
      String errorMsg = 'Network error: ${e.toString()}';
      if (e.toString().contains('TimeoutException')) {
        errorMsg = 'Request timed out after 10 seconds. Please try again.';
      }
      return ApiResponse(success: false, statusCode: 0, error: errorMsg);
    }
  }

  /// POST request
  Future<ApiResponse> post(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    try {
      debugPrint('ApiClient: POST relying on JWT for IDs');
      final url = Uri.parse(_buildUrl(endpoint));
      final requestHeaders = _getHeaders(additionalHeaders: headers);

      debugPrint('POST Request: $url');
      debugPrint('POST Headers: $requestHeaders');
      debugPrint('POST Body: ${body != null ? jsonEncode(body) : "null"}');

      final response = await http
          .post(
            url,
            headers: requestHeaders,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(seconds: 10));

      return _handleResponse(response);
    } catch (e) {
      debugPrint('POST request failed: $e');
      String errorMsg = 'Network error: ${e.toString()}';
      if (e.toString().contains('TimeoutException')) {
        errorMsg = 'Request timed out after 10 seconds. Please try again.';
      }
      return ApiResponse(success: false, statusCode: 0, error: errorMsg);
    }
  }

  /// PATCH request
  Future<ApiResponse> patch(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    try {
      final url = Uri.parse(_buildUrl(endpoint));
      debugPrint('PATCH Request: $url');

      final response = await http
          .patch(
            url,
            headers: _getHeaders(additionalHeaders: headers),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(seconds: 10));

      return _handleResponse(response);
    } catch (e) {
      debugPrint('PATCH request failed: $e');
      String errorMsg = 'Network error: ${e.toString()}';
      if (e.toString().contains('TimeoutException')) {
        errorMsg = 'Request timed out after 10 seconds. Please try again.';
      }
      return ApiResponse(success: false, statusCode: 0, error: errorMsg);
    }
  }

  /// PUT request
  Future<ApiResponse> put(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    try {
      final url = Uri.parse(_buildUrl(endpoint));
      debugPrint('PUT Request: $url');

      final response = await http
          .put(
            url,
            headers: _getHeaders(additionalHeaders: headers),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(seconds: 10));

      return _handleResponse(response);
    } catch (e) {
      debugPrint('PUT request failed: $e');
      String errorMsg = 'Network error: ${e.toString()}';
      if (e.toString().contains('TimeoutException')) {
        errorMsg = 'Request timed out after 10 seconds. Please try again.';
      }
      return ApiResponse(success: false, statusCode: 0, error: errorMsg);
    }
  }

  /// DELETE request
  Future<ApiResponse> delete(
    String endpoint, {
    Map<String, String>? headers,
  }) async {
    try {
      final url = Uri.parse(_buildUrl(endpoint));
      debugPrint('DELETE Request: $url');

      final response = await http
          .delete(url, headers: _getHeaders(additionalHeaders: headers))
          .timeout(const Duration(seconds: 10));

      return _handleResponse(response);
    } catch (e) {
      debugPrint('DELETE request failed: $e');
      String errorMsg = 'Network error: ${e.toString()}';
      if (e.toString().contains('TimeoutException')) {
        errorMsg = 'Request timed out after 10 seconds. Please try again.';
      }
      return ApiResponse(success: false, statusCode: 0, error: errorMsg);
    }
  }

  /// Handle HTTP response
  ApiResponse _handleResponse(http.Response response) {
    debugPrint('Response Status: ${response.statusCode}');
    debugPrint('Response Body: ${response.body}');
    debugPrint('Response Headers: ${response.headers}');

    if (response.statusCode >= 200 && response.statusCode < 300) {
      // Success response
      try {
        final data = response.body.isNotEmpty
            ? jsonDecode(response.body)
            : null;
        return ApiResponse(
          success: true,
          statusCode: response.statusCode,
          data: data,
        );
      } catch (e) {
        return ApiResponse(
          success: false,
          statusCode: response.statusCode,
          error: 'Failed to parse response: ${e.toString()}',
        );
      }
    } else {
      // Error response
      String errorMessage =
          'Request failed with status: ${response.statusCode}';

      try {
        final errorData = jsonDecode(response.body);
        if (errorData is Map && errorData.containsKey('message')) {
          errorMessage = errorData['message'];
        } else if (errorData is Map && errorData.containsKey('error')) {
          errorMessage = errorData['error'];
        }
      } catch (e) {
        // Use default error message
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode,
        error: errorMessage,
      );
    }
  }
}

/// API Response wrapper
class ApiResponse {
  final bool success;
  final int statusCode;
  final dynamic data;
  final String? error;

  ApiResponse({
    required this.success,
    required this.statusCode,
    this.data,
    this.error,
  });

  @override
  String toString() {
    return 'ApiResponse(success: $success, statusCode: $statusCode, data: $data, error: $error)';
  }
}
