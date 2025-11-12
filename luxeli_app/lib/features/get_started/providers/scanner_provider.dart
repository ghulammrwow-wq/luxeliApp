import 'package:flutter/foundation.dart';
import '../model/scan_result_model.dart';

class ScannerProvider extends ChangeNotifier {
  bool _isScanning = false;
  String? _errorMessage;
  ScanResult? _scanResult;
  bool _shouldNavigateToConfirmation = false;

  bool get isScanning => _isScanning;
  String? get errorMessage => _errorMessage;
  ScanResult? get scanResult => _scanResult;
  bool get shouldNavigateToConfirmation => _shouldNavigateToConfirmation;

  void setScanning(bool scanning) {
    _isScanning = scanning;
    _errorMessage = null;
    notifyListeners();
  }

  void setScannedData(String jsonData) {
    try {
      _scanResult = ScanResult.fromQrData(jsonData);
      
      // Check if there are missing required fields
      final missingFieldsMessage = _scanResult!.getMissingFieldsMessage();
      if (missingFieldsMessage.isNotEmpty) {
        _errorMessage = missingFieldsMessage;
        _scanResult = null; // Clear the scan result since it's incomplete
      } else {
        _errorMessage = null;
      }
    } catch (e) {
      _errorMessage = 'Failed to parse scan data: $e';
      _scanResult = null;
    }
    notifyListeners();
  }

  void triggerScanCompletion() {
    if (_scanResult != null) {
      _shouldNavigateToConfirmation = true;
    } else {
      _errorMessage = _errorMessage ?? 'No valid scan data found';
    }
    _isScanning = false;
    notifyListeners();
  }

  void clearNavigationFlag() {
    _shouldNavigateToConfirmation = false;
    notifyListeners();
  }

  void retryScan() {
    _isScanning = false;
    _errorMessage = null;
    _scanResult = null;
    _shouldNavigateToConfirmation = false;
    notifyListeners();
  }
}