import 'package:flutter/foundation.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/services/api_client.dart';
import '../../../core/constants/app_config.dart';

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

  // Camera Controller
  MobileScannerController? _controller;
  MobileScannerController? get controller => _controller;

  // State variables
  bool _isScanning = false;
  bool _isLoading = false;
  String? _errorMessage;
  ScanStatus _scanStatus = ScanStatus.idle;

  // Data variables
  QRScanResult? _qrScanResult;
  Room? _scannedRoom;
  Guest? _assignedGuest;
  String? _roomToken;

  // Getters
  bool get isScanning => _isScanning;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  ScanStatus get scanStatus => _scanStatus;
  QRScanResult? get qrScanResult => _qrScanResult;
  Room? get scannedRoom => _scannedRoom;
  Guest? get assignedGuest => _assignedGuest;
  // Prioritize token from Guest model (fetched from API) over QR data, then guestId as final fallback
  String? get roomToken =>
      _assignedGuest?.token ?? _roomToken ?? _assignedGuest?.guestId;

  // Computed getters
  bool get hasScannedData => _qrScanResult != null;
  bool get hasRoomData => _scannedRoom != null;
  bool get hasGuestData => _assignedGuest != null;
  bool get isRoomAvailable => _scannedRoom?.isAvailable ?? false;
  bool get isRoomOccupied => _scannedRoom?.isOccupied ?? false;

  /// Initialize provider with API client
  QRScannerProvider(AppConfig config) {
    debugPrint('QRScannerProvider initialized');
    final apiClient = ApiClient(config);
    _roomService = RoomService(apiClient);
    _guestService = GuestService(apiClient);
  }

  /// Start scanning mode
  void startScanning() {
    _isScanning = true;
    _scanStatus = ScanStatus.scanning;
    _errorMessage = null;

    if (_controller == null) {
      _controller = MobileScannerController(
        detectionSpeed: DetectionSpeed.noDuplicates,
        facing: CameraFacing.back,
        torchEnabled: false,
        autoStart: true,
      );
    } else {
      _controller!.start();
    }

    notifyListeners();
  }

  /// Stop scanning mode
  void stopScanning() {
    _isScanning = false;
    if (_scanStatus == ScanStatus.scanning) _scanStatus = ScanStatus.idle;
    _controller?.stop();
    notifyListeners();
  }

  /// Process QR code data
  Future<void> processQRCode(String qrData) async {
    try {
      debugPrint('Processing QR code data: $qrData');

      _isScanning = false;
      _isLoading = true;
      _scanStatus = ScanStatus.processing;
      _errorMessage = null;
      notifyListeners();

      // Step 1: Parse QR data
      _qrScanResult = await _parseQRData(qrData);

      // Logging scanned QR data
      debugPrint('--------------------------------------------------');
      debugPrint('🔍 SCANNED QR DATA:');
      debugPrint('   👉 Room ID:   ${_qrScanResult!.roomId}');
      debugPrint('   👉 Room Name: ${_qrScanResult!.roomName}');
      debugPrint('   👉 Partner ID: ${_qrScanResult!.partnerId ?? "N/A"}');
      if (_qrScanResult!.additionalData != null) {
        debugPrint('   👉 Extra:     ${_qrScanResult!.additionalData}');
      }
      debugPrint('--------------------------------------------------');

      final partnerId = _qrScanResult?.partnerId ?? '';

      if (partnerId.isEmpty) {
        debugPrint(
          '⚠️ partnerId missing in QR. Attempting to fetch by Room ID only...',
        );
      }

      // Step 2: Fetch room data using roomId + partnerId
      await _fetchRoomData(partnerId, _qrScanResult!.roomId);

      // Logging room fetch
      if (_scannedRoom != null) {
        debugPrint('--------------------------------------------------');
        debugPrint('🏨 FETCHED ROOM DATA:');
        debugPrint('   👉 Room ID:     ${_scannedRoom!.roomId}');
        debugPrint('   👉 Room Name:   ${_scannedRoom!.roomName}');
        debugPrint('   👉 Status:      ${_scannedRoom!.statusText}');
        debugPrint('   👉 Is Occupied: ${_scannedRoom!.isOccupied}');
        debugPrint('   👉 FULL DATA:   ${_scannedRoom!.toJson()}');
        debugPrint('--------------------------------------------------');
      }

      // Step 3: Fetch guest if room is occupied
      await _fetchGuestForRoom();

      // Logging guest fetch
      if (_assignedGuest != null) {
        debugPrint('--------------------------------------------------');
        debugPrint('👤 FETCHED GUEST DATA:');
        debugPrint('   👉 Name:      ${_assignedGuest!.guestName}');
        debugPrint('   👉 Check-in:  ${_assignedGuest!.formattedCheckIn}');
        debugPrint('   👉 Check-out: ${_assignedGuest!.formattedCheckOut}');
        debugPrint('--------------------------------------------------');
      } else if (_scannedRoom?.isOccupied == true) {
        debugPrint('⚠️ Room is occupied but NO GUEST data found.');
      } else {
        debugPrint('✅ Room is available.');
      }

      // Extraction of token/ID which might be the Guest_JWT_Token
      final responseData = _qrScanResult?.additionalData;
      _roomToken =
          responseData?['token']?.toString() ??
          responseData?['guestToken']?.toString();

      _scanStatus = ScanStatus.success;
      _isLoading = false;
      debugPrint(
        'QR code processing completed successfully. Token found: ${_roomToken != null}',
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Error processing QR code: $e');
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
      debugPrint('Fetching room data for roomId: $roomId');
      _scannedRoom = await _roomService.fetchRoomById(partnerId, roomId);
      debugPrint(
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
      debugPrint('Room is available - no guest assigned');
      return;
    }

    if (_scannedRoom!.isOccupied) {
      try {
        debugPrint('Room is occupied - fetching guest via partnerId + roomId');
        _assignedGuest = await _guestService.fetchGuestByRoomId(
          partnerId: _scannedRoom!.partnerId!,
          roomId: _scannedRoom!.roomId,
        );
        if (_assignedGuest == null) {
          debugPrint('No guest found for this room.');
        } else {
          debugPrint(
            'Guest found. Token present: ${_assignedGuest?.token != null}',
          );
        }
      } catch (e) {
        debugPrint('Failed to fetch guest data: $e');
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
      return 'An error occurred: ${errorStr.length > 50 ? '${errorStr.substring(0, 50)}...' : errorStr}';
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
    _roomToken = null;
    notifyListeners();
    debugPrint('Scanner reset to initial state');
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
      debugPrint('Guest request submitted successfully');
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  @override
  void dispose() {
    debugPrint('QRScannerProvider disposed');
    _controller?.dispose();
    super.dispose();
  }
}
