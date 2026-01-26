import 'package:flutter/foundation.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/services/api_client.dart';
import '../../../core/constants/app_config.dart';

import '../models/room_model.dart';
import '../models/guest_model.dart';
import '../models/qr_scan_result.dart';
import '../services/room_service.dart';
import '../services/guest_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../auth/services/auth_service.dart';

/// Scan status enum to track the current state of scanning
enum ScanStatus { idle, scanning, processing, success, error }

/// QR Scanner Provider
/// Manages QR scanning, room fetching, and guest data retrieval
/// Guest is fetched purely by roomId + partnerId
class QRScannerProvider extends ChangeNotifier {
  // Services
  late final RoomService _roomService;
  late final GuestService _guestService;
  late final AuthService _authService;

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
  QRScannerProvider(AppConfig config) : this._(ApiClient(config), config);

  QRScannerProvider._(ApiClient apiClient, AppConfig config)
    : _roomService = RoomService(apiClient),
      _guestService = GuestService(apiClient),
      _authService = AuthService(config) {
    debugPrint('QRScannerProvider initialized');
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
      _isScanning = false;
      _isLoading = true;
      _scanStatus = ScanStatus.processing;
      _errorMessage = null;
      notifyListeners();

      _qrScanResult = await _parseQRData(qrData);

      debugPrint(
        '🔍 SCANNED: ${_qrScanResult!.roomName} (${_qrScanResult!.roomId})',
      );

      final partnerId = _qrScanResult?.partnerId ?? '';
      await _fetchRoomData(partnerId, _qrScanResult!.roomId);

      if (_scannedRoom != null) {
        debugPrint(
          '🏨 ROOM: ${_scannedRoom!.roomName} (${_scannedRoom!.statusText})',
        );
      }

      await _fetchGuestForRoom();

      if (_assignedGuest != null) {
        debugPrint('👤 GUEST: ${_assignedGuest!.guestName}');

        // ---------- AUTHENTICATION FLOW START (MOVED) ----------
        // Authenticate using the FETCHED guestId + partnerId/roomId
        if (_scannedRoom != null) {
          final pId = _scannedRoom!.partnerId ?? '';
          final rId = _scannedRoom!.roomId;
          final gId = _assignedGuest!.guestId;

          if (pId.isNotEmpty && rId.isNotEmpty && gId.isNotEmpty) {
            debugPrint(
              'Auth Flow: Authenticating Fetched Guest -> P:$pId, R:$rId, G:$gId',
            );
            try {
              final token = await _authService.authenticateGuest(
                partnerId: pId,
                roomId: rId,
                guestId: gId,
              );

              if (token != null) {
                debugPrint('✅ AUTH TOKEN RECEIVED: $token');

                // Store in SharedPreferences
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString('auth_token', token);
                if (pId.isNotEmpty) {
                  await prefs.setString('partner_id', pId);
                }
                debugPrint(
                  '💾 Token and Partner ID stored in SharedPreferences',
                );

                // Assign to provider state
                _roomToken = token;
              } else {
                debugPrint('⚠️ Auth Warning: No token returned from API');
              }
            } catch (e) {
              debugPrint('❌ Auth Error: $e');
              // We log but maybe don't want to block the entire flow if auth fails?
              // User: "Handle error cases".
              // If auth fails, we probably shouldn't proceed to successful state.
              _errorMessage = "Authentication Failed: ${e.toString()}";
              _scanStatus = ScanStatus.error;
              _isLoading = false;
              notifyListeners();
              return;
            }
          }
        }
        // ---------- AUTHENTICATION FLOW END ----------
      }

      final responseData = _qrScanResult?.additionalData;

      // Fix: Only use token from QR additional data if we haven't already authenticated via API
      _roomToken ??=
          responseData?['token']?.toString() ??
          responseData?['guestToken']?.toString();

      _scanStatus = ScanStatus.success;
      _isLoading = false;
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
