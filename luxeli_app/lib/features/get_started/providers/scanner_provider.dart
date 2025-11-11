import 'package:flutter/material.dart';
import '../model/confirmation_info_model.dart';
import '../model/scan_result_model.dart';

class ScannerProvider extends ChangeNotifier {
  bool _isScanning = false;
  String? _scannedData;
  bool _shouldNavigateToConfirmation = false;
  ConfirmationInfo? _confirmationInfo;
  ScanResult? _scanResult;
  String? _errorMessage;

  bool get isScanning => _isScanning;
  String? get scannedData => _scannedData;
  bool get shouldNavigateToConfirmation => _shouldNavigateToConfirmation;
  ConfirmationInfo? get confirmationInfo => _confirmationInfo;
  ScanResult? get scanResult => _scanResult;
  String? get errorMessage => _errorMessage;

  void setScanning(bool value) {
    _isScanning = value;
    notifyListeners();
  }

  void setScannedData(String? data) {
    _scannedData = data;
    _errorMessage = null; // Clear any previous error

    // Parse the scanned data into confirmation info and scan result
    if (data != null) {
      try {
        // Parse into scan result (new functionality)
        _scanResult = ScanResult.fromQrData(data);

        // Create confirmation info from scan result for backward compatibility
        if (_scanResult != null) {
          _confirmationInfo = ConfirmationInfo(
            fullName: _scanResult!.userName,
            phoneNumber: 'N/A', // Not provided in new format
            checkIn: _scanResult!.checkIn,
            checkOut: _scanResult!.checkOut,
          );
        }

        // Check if the room is assigned
        if (!_scanResult!.isAssigned) {
          _errorMessage =
              'This room is not assigned to any guest or scan data is incomplete.';
        }
      } catch (e) {
        print('Error parsing QR data: $e');
        // Fallback to default data
        _confirmationInfo = ConfirmationInfo(
          fullName: 'Unknown Guest',
          phoneNumber: 'Unknown',
          checkIn: 'Unknown',
          checkOut: 'Unknown',
        );

        _scanResult = ScanResult.error(e.toString());
        _errorMessage = 'Failed to parse QR code data.';
      }
    }
    notifyListeners();
  }

  void triggerScanCompletion() {
    _isScanning = false;
    // Only navigate to confirmation if there's no error and room is assigned
    if (_errorMessage == null && (_scanResult?.isAssigned ?? false)) {
      _shouldNavigateToConfirmation = true;
    } else {
      // Ensure navigation flag is false if there's an error
      _shouldNavigateToConfirmation = false;
    }
    notifyListeners();
  }

  void resetScan() {
    _isScanning = false;
    _scannedData = null;
    _shouldNavigateToConfirmation = false;
    _confirmationInfo = null;
    _scanResult = null;
    _errorMessage = null;
    notifyListeners();
  }

  void clearNavigationFlag() {
    _shouldNavigateToConfirmation = false;
    notifyListeners();
  }

  void retryScan() {
    resetScan();
    // In a real implementation, you would restart the camera scanning here
    // For now, we'll simulate a new scan
    setScanning(true);
    // Simulate scanning delay with the new data format
    Future.delayed(Duration(seconds: 2), () {
      // Simulate successful scan with sample data in new JSON format
      setScannedData(
        '{"roomNumber":"#03","checkIn":"13 nov. 2025, 12:12","checkOut":"20 nov. 2025, 00:12"}',
      );
      // Simulate processing delay
      Future.delayed(Duration(milliseconds: 500), () {
        triggerScanCompletion();
      });
    });
  }
}
