class ApiEndpoints {
  static const String _baseUrl = 'https://luxeli-superadmin.vercel.app';

  static const String housekeepingRequests =
      '$_baseUrl/api/partner/housekeeping-requests';
  static const String myHousekeepingRequests =
      '$_baseUrl/api/partner/housekeeping-requests/my';

  static const String requestsManagement =
      '$_baseUrl/api/partner/requests-management';

  static const String bookingSettings =
      '$_baseUrl/api/partner/booking-settings';

  static const String bookingInternRequests =
      '$_baseUrl/api/partner/booking-intern-requests';

  static const String activityRequests =
      '$_baseUrl/api/partner/activity-requests';

  static const String inRoomDeliveryRequests =
      '$_baseUrl/api/partner/in-room-delivery-request';

  static const String customizedServiceRequests =
      '$_baseUrl/api/partner/customized-service-requests';

  static const String laundryRequests =
      '$_baseUrl/api/partner/laundary-request';
}
