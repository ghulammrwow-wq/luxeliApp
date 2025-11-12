import 'package:flutter/foundation.dart';
import '../model/scan_result_model.dart';

class ScannerProvider extends ChangeNotifier {
  bool _isScanning = false;
  String? _errorMessage;
  ScanResult? _scanResult;
  bool _shouldNavigateToConfirmation = false;
  String? _rawScannedData; // Store the raw JSON data

  bool get isScanning => _isScanning;
  String? get errorMessage => _errorMessage;
  ScanResult? get scanResult => _scanResult;
  bool get shouldNavigateToConfirmation => _shouldNavigateToConfirmation;
  String? get rawScannedData => _rawScannedData; // Getter for raw data

  void setScanning(bool scanning) {
    _isScanning = scanning;
    _errorMessage = null;
    notifyListeners();
  }

  void setScannedData(String jsonData) {
    try {
      // Store the raw JSON data
      _rawScannedData = jsonData;
      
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
      _rawScannedData = null;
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
    _rawScannedData = null; // Clear raw data too
    notifyListeners();
  }
  
  // Method to get parsed data as a map
  Map<String, String>? getParsedData() {
    if (_rawScannedData == null) return null;
    
    try {
      // Parse the JSON data and return as a map
      final dataMap = <String, String>{};
      
      // Remove the outer braces
      final content = _rawScannedData!.substring(1, _rawScannedData!.length - 1);
      
      // Split by comma but be careful about commas in values
      final pairs = <String>[];
      var currentPair = '';
      var inQuotes = false;
      
      for (var i = 0; i < content.length; i++) {
        final char = content[i];
        
        if (char == '"' && (i == 0 || content[i - 1] != '\\')) {
          inQuotes = !inQuotes;
        }
        
        if (char == ',' && !inQuotes) {
          pairs.add(currentPair);
          currentPair = '';
        } else {
          currentPair += char;
        }
      }
      
      if (currentPair.isNotEmpty) {
        pairs.add(currentPair);
      }
      
      // Now parse each key-value pair
      for (final pair in pairs) {
        final colonIndex = pair.indexOf(':');
        if (colonIndex != -1) {
          var key = pair.substring(0, colonIndex).trim();
          var value = pair.substring(colonIndex + 1).trim();
          
          // Remove quotes if present
          if (key.startsWith('"') && key.endsWith('"')) {
            key = key.substring(1, key.length - 1);
          }
          if (value.startsWith('"') && value.endsWith('"')) {
            value = value.substring(1, value.length - 1);
          }
          
          dataMap[key] = value;
        }
      }
      
      return dataMap;
    } catch (e) {
      return null;
    }
  }
}