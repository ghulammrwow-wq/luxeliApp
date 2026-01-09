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

/// QR Scanner Provider
/// Manages QR scanning, room fetching, and guest data retrieval
/// Guest is fetched purely by roomId + partnerId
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
    if (_scanStatus == ScanStatus.scanning) _scanStatus = ScanStatus.idle;
    notifyListeners();
  }

  /// Process QR code data
  Future<void> processQRCode(String qrData) async {
    try {
      AppLogger.log('Processing QR code data: $qrData');

      _isScanning = false;
      _isLoading = true;
      _scanStatus = ScanStatus.processing;
      _errorMessage = null;
      notifyListeners();

      // Step 1: Parse QR data
      _qrScanResult = await _parseQRData(qrData);

      // Logging scanned QR data
      AppLogger.log('--------------------------------------------------');
      AppLogger.log('🔍 SCANNED QR DATA:');
      AppLogger.log('   👉 Room ID:   ${_qrScanResult!.roomId}');
      AppLogger.log('   👉 Room Name: ${_qrScanResult!.roomName}');
      AppLogger.log('   👉 Partner ID: ${_qrScanResult!.partnerId ?? "N/A"}');
      if (_qrScanResult!.additionalData != null) {
        AppLogger.log('   👉 Extra:     ${_qrScanResult!.additionalData}');
      }
      AppLogger.log('--------------------------------------------------');

      final partnerId = _qrScanResult?.partnerId ?? '';

      if (partnerId.isEmpty) {
        AppLogger.log(
          '⚠️ partnerId missing in QR. Attempting to fetch by Room ID only...',
        );
      }

      // Step 2: Fetch room data using roomId + partnerId
      await _fetchRoomData(partnerId, _qrScanResult!.roomId);

      // Logging room fetch
      if (_scannedRoom != null) {
        AppLogger.log('--------------------------------------------------');
        AppLogger.log('🏨 FETCHED ROOM DATA:');
        AppLogger.log('   👉 Room ID:     ${_scannedRoom!.roomId}');
        AppLogger.log('   👉 Room Name:   ${_scannedRoom!.roomName}');
        AppLogger.log('   👉 Status:      ${_scannedRoom!.statusText}');
        AppLogger.log('   👉 Is Occupied: ${_scannedRoom!.isOccupied}');
        AppLogger.log('   👉 FULL DATA:   ${_scannedRoom!.toJson()}');
        AppLogger.log('--------------------------------------------------');
      }

      // Step 3: Fetch guest if room is occupied
      await _fetchGuestForRoom();

      // Logging guest fetch
      if (_assignedGuest != null) {
        AppLogger.log('--------------------------------------------------');
        AppLogger.log('👤 FETCHED GUEST DATA:');
        AppLogger.log('   👉 Name:      ${_assignedGuest!.guestName}');
        AppLogger.log('   👉 Check-in:  ${_assignedGuest!.formattedCheckIn}');
        AppLogger.log('   👉 Check-out: ${_assignedGuest!.formattedCheckOut}');
        AppLogger.log('--------------------------------------------------');
      } else if (_scannedRoom?.isOccupied == true) {
        AppLogger.log('⚠️ Room is occupied but NO GUEST data found.');
      } else {
        AppLogger.log('✅ Room is available.');
      }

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

  /// Parse QR code data
  Future<QRScanResult> _parseQRData(String qrData) async {
    try {
      return QRScanResult.fromQRData(qrData);
    } catch (e) {
      throw Exception(
        'Invalid QR code format. Please scan a valid room QR code.',
      );
    }
  }

  /// Fetch room data
  Future<void> _fetchRoomData(String partnerId, String roomId) async {
    try {
      AppLogger.log('Fetching room data for roomId: $roomId');
      _scannedRoom = await _roomService.fetchRoomById(partnerId, roomId);
      AppLogger.log(
        'Room data fetched: ${_scannedRoom!.roomName} - ${_scannedRoom!.statusText}',
      );
    } catch (e) {
      throw Exception('Failed to fetch room: ${e.toString()}');
    }
  }

  /// Fetch guest using roomId + partnerId
  Future<void> _fetchGuestForRoom() async {
    if (_scannedRoom == null) return;

    if (_scannedRoom!.isAvailable) {
      _assignedGuest = null;
      AppLogger.log('Room is available - no guest assigned');
      return;
    }

    if (_scannedRoom!.isOccupied) {
      try {
        AppLogger.log(
          'Room is occupied - fetching guest via partnerId + roomId',
        );
        _assignedGuest = await _guestService.fetchGuestByRoomId(
          partnerId: _scannedRoom!.partnerId!,
          roomId: _scannedRoom!.roomId,
        );
        if (_assignedGuest == null) {
          AppLogger.log('No guest found for this room.');
        }
      } catch (e) {
        AppLogger.logError('Failed to fetch guest data: $e');
        _assignedGuest = null;
      }
    }
  }

  /// Get user-friendly error message
  String _getErrorMessage(dynamic error) {
    final errorStr = error.toString();

    if (errorStr.contains('Invalid QR code')) {
      return 'Invalid QR code. Please scan a valid room QR.';
    } else if (errorStr.contains('401')) {
      return 'Session expired (401). Please log in again.';
    } else if (errorStr.contains('404')) {
      return 'Room or guest not found (404).';
    } else if (errorStr.contains('405')) {
      return 'Method not allowed (405).';
    } else if (errorStr.contains('Network error')) {
      return 'Connection error. Please check your internet.';
    } else {
      return 'An error occurred: ${errorStr.length > 50 ? errorStr.substring(0, 50) + '...' : errorStr}';
    }
  }

  /// Reset scanner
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

  /// Stop navigation loops by setting status to idle without clearing room data
  void setIdle() {
    _scanStatus = ScanStatus.idle;
    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _errorMessage = null;
    if (_scanStatus == ScanStatus.error) _scanStatus = ScanStatus.idle;
    notifyListeners();
  }

  /// Retry last scan
  Future<void> retryScan() async {
    if (_qrScanResult != null) {
      final qrData = _qrScanResult!.toJson().toString();
      await processQRCode(qrData);
    } else {
      resetScanner();
      startScanning();
    }
  }

  /// Submit guest request
  Future<void> submitGuestRequest(String fullName, String phoneNumber) async {
    if (_scannedRoom == null) throw Exception('No room scanned');

    try {
      _isLoading = true;
      notifyListeners();

      await _guestService.submitAccessRequest(
        roomId: _scannedRoom!.roomId,
        roomName: _scannedRoom!.roomName,
        guestName: fullName,
        guestPhone: phoneNumber,
        partnerId: _scannedRoom!.partnerId ?? '',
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
