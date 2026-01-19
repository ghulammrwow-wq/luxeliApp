import 'package:flutter/foundation.dart';
import '../../../core/services/api_client.dart';
import '../../../core/constants/app_config.dart';

class AuthService {
  final ApiClient _apiClient;

  AuthService(AppConfig config) : _apiClient = ApiClient(config);

  Future<String?> authenticateGuest({
    required String partnerId,
    required String roomId,
    required String guestId,
  }) async {
    try {
      debugPrint('Authenticating Guest: $guestId on Room: $roomId');

      // Assuming a standard auth endpoint structure. Adjust path as needed.
      // Since specific endpoint wasn't provided, we use a likely convention.
      final response = await _apiClient.post(
        '/api/guest/auth/create-token',
        body: {'partnerId': partnerId, 'roomId': roomId, 'guestId': guestId},
      );

      // Fix: ApiClient methods return ApiResponse object, not Map directly.
      if (response.success &&
          response.data != null &&
          response.data['token'] != null) {
        return response.data['token'].toString();
      }

      // Optional: Log error if needed
      if (!response.success) {
        debugPrint('Auth API Error: ${response.error}');
      }

      return null;
    } catch (e) {
      debugPrint('Authentication Failed: $e');
      rethrow;
    }
  }
}
