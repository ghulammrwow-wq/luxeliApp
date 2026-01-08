import 'package:flutter/foundation.dart';
import '../../../core/services/api_client.dart';
import '../../../core/constants/app_config.dart';
import '../../../core/utils/app_logger.dart';
import '../models/room_model.dart';
import '../models/guest_model.dart';
import '../models/qr_scan_result.dart';
import '../services/room_service.dart';
import '../services/guest_service.dart';

/// Scan status enum to track the current state of scanning
enum ScanStatus { idle, scanning, processing, success, error }

/// Enhanced QR Scanner Provider with MongoDB integration
/// Manages QR scanning, room fetching, and guest data retrieval
class QRScannerProvider extends ChangeNotifier {
  // Services
  late final RoomService _roomService;
  late final GuestService _guestService;

  // State variables
  bool _isScanning = false;
  bool _isLoading = false;
  String? _errorMessage;
  ScanStatus _scanStatus = ScanStatus.idle;

  // Data variables
  QRScanResult? _qrScanResult;
  Room? _scannedRoom;
  Guest? _assignedGuest;

  // Getters
  bool get isScanning => _isScanning;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  ScanStatus get scanStatus => _scanStatus;
  QRScanResult? get qrScanResult => _qrScanResult;
  Room? get scannedRoom => _scannedRoom;
  Guest? get assignedGuest => _assignedGuest;

  // Computed getters
  bool get hasScannedData => _qrScanResult != null;
  bool get hasRoomData => _scannedRoom != null;
  bool get hasGuestData => _assignedGuest != null;
  bool get isRoomAvailable => _scannedRoom?.isAvailable ?? false;
  bool get isRoomOccupied => _scannedRoom?.isOccupied ?? false;

  /// Initialize provider with API client
  QRScannerProvider(AppConfig config) {
    final apiClient = ApiClient(config);
    _roomService = RoomService(apiClient);
    _guestService = GuestService(apiClient);
  }

  /// Start scanning mode
  void startScanning() {
    _isScanning = true;
    _scanStatus = ScanStatus.scanning;
    _errorMessage = null;
    notifyListeners();
  }

  /// Stop scanning mode
  void stopScanning() {
    _isScanning = false;
    if (_scanStatus == ScanStatus.scanning) {
      _scanStatus = ScanStatus.idle;
    }
    notifyListeners();
  }

  /// Main method to process QR code data
  /// This orchestrates the entire flow: parse QR → fetch room → check status → fetch guest if needed
  Future<void> processQRCode(String qrData) async {
    try {
      AppLogger.log('Processing QR code data: $qrData');

      // Stop scanning and start processing
      _isScanning = false;
      _isLoading = true;
      _scanStatus = ScanStatus.processing;
      _errorMessage = null;
      notifyListeners();

      // Step 1: Parse QR data
      _qrScanResult = await _parseQRData(qrData);

      // LOGGING FOR DEBUGGING
      AppLogger.log('--------------------------------------------------');
      AppLogger.log('🔍 SCANNED QR DATA:');
      AppLogger.log('   👉 Room ID:   ${_qrScanResult!.roomId}');
      AppLogger.log('   👉 Room Name: ${_qrScanResult!.roomName}');
      AppLogger.log('   👉 Partner ID: ${_qrScanResult!.partnerId ?? "N/A"}');
      if (_qrScanResult!.additionalData != null) {
        AppLogger.log('   👉 Extra:     ${_qrScanResult!.additionalData}');
      }
      AppLogger.log('--------------------------------------------------');

      // Step 2: Fetch public room data using partnerId and roomId (MongoDB ID)
      final partnerId = _qrScanResult?.partnerId ?? '';

      if (partnerId.isEmpty) {
        AppLogger.log(
          '⚠️ partnerId missing in QR. Attempting to fetch by Room ID only...',
        );
      }

      await _fetchRoomData(partnerId, _qrScanResult!.roomId);

      // LOGGING FOR DEBUGGING
      if (_scannedRoom != null) {
        AppLogger.log('--------------------------------------------------');
        AppLogger.log('🏨 FETCHED PUBLIC ROOM DATA:');
        AppLogger.log('   👉 Room ID:     ${_scannedRoom!.roomId}');
        AppLogger.log('   👉 Room Name:   ${_scannedRoom!.roomName}');
        AppLogger.log('   👉 Status:      ${_scannedRoom!.statusText}');
        AppLogger.log('   👉 Is Occupied: ${_scannedRoom!.isOccupied}');
        AppLogger.log('   👉 FULL DATA:   ${_scannedRoom!.toJson()}');
        AppLogger.log('--------------------------------------------------');
      }

      // Step 3: Check room status and fetch guest if occupied
      await _checkRoomStatusAndFetchGuest();

      if (_assignedGuest != null) {
        // LOGGING FOR DEBUGGING
        AppLogger.log('--------------------------------------------------');
        AppLogger.log('👤 FETCHED GUEST DATA (from API):');
        AppLogger.log('   👉 Name:      ${_assignedGuest!.guestName}');
        AppLogger.log('   👉 Email:     ${_assignedGuest!.guestEmail}');
        AppLogger.log('   👉 Check-in:  ${_assignedGuest!.formattedCheckIn}');
        AppLogger.log('   👉 Check-out: ${_assignedGuest!.formattedCheckOut}');
        AppLogger.log('--------------------------------------------------');
      } else if (_scannedRoom?.isOccupied == true) {
        AppLogger.log('⚠️ Room is occupied but NO GUEST data found.');
      } else {
        AppLogger.log('✅ Room is available.');
      }

      // Success!
      _scanStatus = ScanStatus.success;
      _isLoading = false;
      AppLogger.log('QR code processing completed successfully');
      notifyListeners();
    } catch (e) {
      AppLogger.logError('Error processing QR code: $e');
      _errorMessage = _getErrorMessage(e);
      _scanStatus = ScanStatus.error;
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Parse QR code data to extract roomId and roomName
  Future<QRScanResult> _parseQRData(String qrData) async {
    try {
      return QRScanResult.fromQRData(qrData);
    } catch (e) {
      throw Exception(
        'Invalid QR code format. Please scan a valid room QR code.',
      );
    }
  }

  /// Fetch room data from Public API
  Future<void> _fetchRoomData(String partnerId, String roomId) async {
    try {
      AppLogger.log('Fetching public room data for roomId: $roomId');
      _scannedRoom = await _roomService.fetchRoomById(partnerId, roomId);
      AppLogger.log(
        'Room data fetched: ${_scannedRoom!.roomName} - ${_scannedRoom!.statusText}',
      );
    } catch (e) {
      throw Exception('Failed to verify room: ${e.toString()}');
    }
  }

  /// Check room status and fetch guest data if provided in room response
  Future<void> _checkRoomStatusAndFetchGuest() async {
    if (_scannedRoom == null) {
      throw Exception('Room data not available');
    }

    AppLogger.log('Checking room status: ${_scannedRoom!.statusText}');

    // If API returned guest object directly (Optimization)
    if (_scannedRoom!.guest != null) {
      AppLogger.log('Guest data found in room response');
      _assignedGuest = _scannedRoom!.guest;
      return;
    }

    if (_scannedRoom!.isAvailable) {
      // Room is empty - no guest to fetch
      AppLogger.log('Room is available - no guest assigned');
      _assignedGuest = null;
    } else if (_scannedRoom!.isOccupied) {
      // Room is occupied but guest not nested - fetch separately using correct IDs
      AppLogger.log('Room is occupied - fetching linked guest data (Fallback)');
      if (_scannedRoom!.partnerId != null && _scannedRoom!.roomId.isNotEmpty) {
        await _fetchGuestData(
          partnerId: _scannedRoom!.partnerId!,
          roomId: _scannedRoom!.roomId,
        );
      } else {
        AppLogger.logError(
          'Cannot fetch guest - partnerId or roomId missing in room data',
        );
        _assignedGuest = null;
      }
    }
  }

  /// Fetch guest data from MongoDB API (Fallback method)
  Future<void> _fetchGuestData({
    required String partnerId,
    required String roomId,
  }) async {
    try {
      AppLogger.log('Fetching guest data for roomId: $roomId');
      _assignedGuest = await _guestService.fetchGuestByRoomId(
        partnerId: partnerId,
        roomId: roomId,
      );
      if (_assignedGuest != null) {
        AppLogger.log('Guest data fetched: ${_assignedGuest!.guestName}');
      } else {
        AppLogger.log('No guest found for this room.');
      }
    } catch (e) {
      // If guest not found, it's not a critical error
      AppLogger.logError('Failed to fetch guest data: $e');
      _assignedGuest = null;
    }
  }

  /// Get user-friendly error message with developer-friendly hints
  String _getErrorMessage(dynamic error) {
    final errorStr = error.toString();

    if (errorStr.contains('Invalid QR code')) {
      return 'Invalid QR code. Please scan a valid room QR.';
    } else if (errorStr.contains('401')) {
      return 'Session expired (401). Please log in again.';
    } else if (errorStr.contains('404')) {
      if (errorStr.contains('guest')) {
        return 'No guest assigned to this room yet (404).';
      }
      return 'Room or resource not found (404).';
    } else if (errorStr.contains('405')) {
      return 'Method not allowed (405). Check if GET/POST is correct.';
    } else if (errorStr.contains('Network error')) {
      return 'Connection error. Please check your internet.';
    } else {
      return 'An error occurred: ${errorStr.length > 50 ? errorStr.substring(0, 50) + '...' : errorStr}';
    }
  }

  /// Reset scanner to initial state
  void resetScanner() {
    _isScanning = false;
    _isLoading = false;
    _errorMessage = null;
    _scanStatus = ScanStatus.idle;
    _qrScanResult = null;
    _scannedRoom = null;
    _assignedGuest = null;
    notifyListeners();
    AppLogger.log('Scanner reset to initial state');
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    if (_scanStatus == ScanStatus.error) {
      _scanStatus = ScanStatus.idle;
    }
    notifyListeners();
  }

  /// Retry last scan (useful after error)
  Future<void> retryScan() async {
    if (_qrScanResult != null) {
      final qrData = _qrScanResult!.toJson().toString();
      await processQRCode(qrData);
    } else {
      resetScanner();
      startScanning();
    }
  }

  /// Submit guest access request
  Future<void> submitGuestRequest(String fullName, String phoneNumber) async {
    if (_scannedRoom == null) {
      throw Exception('No room scanned');
    }

    try {
      _isLoading = true;
      notifyListeners();

      await _guestService.submitAccessRequest(
        roomId: _scannedRoom!.roomId,
        roomName: _scannedRoom!.roomName,
        guestName: fullName,
        guestPhone: phoneNumber,
        partnerId: _scannedRoom?.partnerId ?? '',
      );

      _isLoading = false;
      notifyListeners();
      AppLogger.log('Guest request submitted successfully');
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  @override
  void dispose() {
    AppLogger.log('QRScannerProvider disposed');
    super.dispose();
  }
}
