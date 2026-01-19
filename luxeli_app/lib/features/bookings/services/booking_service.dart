import 'package:luxeli_app/core/services/api_client.dart';
import 'package:luxeli_app/core/constants/api_endpoints.dart';

class BookingService {
  final ApiClient _apiClient;

  BookingService(this._apiClient);

  Future<List<dynamic>> fetchBookingSettings(String partnerId) async {
    final response = await _apiClient.get(
      '${ApiEndpoints.bookingSettings}?partnerId=$partnerId',
    );

    if (response.error != null) {
      throw Exception(response.error);
    }

    // Assuming the response structure is { success: true, data: [...] } or { success: true, data: { services: [...] } }
    // Adjust based on actual API response. Usually it's in response.data['data']
    final data = response.data;

    if (data['data'] is List) {
      return data['data'];
    } else if (data['data'] != null && data['data']['bookings'] is List) {
      return data['data']['bookings'];
    } else if (data['data'] != null && data['data']['services'] is List) {
      return data['data']['services'];
    }

    return [];
  }
}
