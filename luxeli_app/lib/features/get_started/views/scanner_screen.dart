import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../providers/app_provider.dart';
import '../providers/scanner_provider.dart';
import '../widgets/scanner_frame.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  bool _isScanning = false; // Track scanning state

  @override
  void initState() {
    super.initState();
  }

  Future<void> _startBarcodeScanning() async {
    if (_isScanning) return;
    
    final scannerProvider = context.read<ScannerProvider>();
    scannerProvider.setScanning(true);
    setState(() {
      _isScanning = true;
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Consumer2<GetStartedScreenProvider, ScannerProvider>(
          builder: (context, appProvider, scannerProvider, child) {
            if (scannerProvider.shouldNavigateToConfirmation) {
              scannerProvider.clearNavigationFlag();
              WidgetsBinding.instance.addPostFrameCallback((_) {
                Navigator.of(context).pushReplacementNamed('/confirmation');
              });
            }

            return Stack(
              children: [
                // Background (camera view will be shown when scanning)
                Container(
                  width: double.infinity,
                  height: double.infinity,
                  color: Colors.black,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.camera_alt, size: 100, color: Colors.white38),
                        SizedBox(height: 20),
                        Text(
                          'Press scan button to start',
                          style: TextStyle(color: Colors.white70, fontSize: 24),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Camera will activate when scanning',
                          style: TextStyle(color: Colors.white54, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ),
                
                // Scanner frame overlay (centered)
                Center(child: ScannerFrame()),

                // Top bar
                _buildTopBar(context),

                // Status information overlay (positioned within the scanner frame)
                if (scannerProvider.scanResult != null && !scannerProvider.isScanning)
                  _buildStatusOverlay(scannerProvider),

                // Error message overlay (positioned within the scanner frame)
                if (scannerProvider.errorMessage != null)
                  _buildErrorOverlay(scannerProvider),

                // Scan button (only show when not scanning)
                if (!_isScanning)
                  _buildScanButton(scannerProvider),

                // QR Scanner overlay (only visible when scanning)
                if (_isScanning)
                  _buildQRScannerOverlay(scannerProvider),

                // Bottom section
                _buildBottomSection(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildQRScannerOverlay(ScannerProvider scannerProvider) {
    return Positioned.fill(
      child: MobileScanner(
        fit: BoxFit.cover,
        onDetect: (capture) {
          if (!_isScanning) return; // Prevent multiple scans
          
          final List<Barcode> barcodes = capture.barcodes;
          if (barcodes.isNotEmpty) {
            final String? code = barcodes.first.rawValue;
            if (code != null) {
              setState(() {
                _isScanning = false;
              });
              
              // Process the scanned data
              scannerProvider.setScannedData(code);
              
              // Trigger completion after a short delay
              Future.delayed(Duration(milliseconds: 500), () {
                scannerProvider.triggerScanCompletion();
              });
            }
          }
        },
      ),
    );
  }

  Widget _buildStatusOverlay(ScannerProvider scannerProvider) {
    final scanResult = scannerProvider.scanResult!;
    return Positioned(
      top: 100, // Adjusted positioning
      left: 40, // Adjusted positioning
      right: 40, // Adjusted positioning
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white70,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Scan Result',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Name: ${scanResult.userName}',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            Text(
              'Phone: ${scanResult.phoneNumber}',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            Text(
              'Room: ${scanResult.roomNumber}',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            Text(
              'Check-in: ${scanResult.checkIn}',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            Text(
              'Check-out: ${scanResult.checkOut}',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorOverlay(ScannerProvider scannerProvider) {
    return Positioned(
      top: 100, // Adjusted positioning
      left: 40, // Adjusted positioning
      right: 40, // Adjusted positioning
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.9),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.error, color: Colors.white, size: 24),
                SizedBox(width: 8),
                Text(
                  'Scan Error',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              scannerProvider.errorMessage!,
              style: TextStyle(fontSize: 16, color: Colors.white),
            ),
            SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    context.read<ScannerProvider>().retryScan();
                    setState(() {
                      _isScanning = false;
                    });
                  },
                  child: Text(
                    'Try Again',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScanButton(ScannerProvider scannerProvider) {
    return Positioned(
      bottom: 100,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: IconButton(
            icon: Icon(Icons.crop_free, color: Colors.black),
            onPressed: () {
              _startBarcodeScanning();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            bottom: BorderSide(color: Color(0xFFE2E2E2), width: 1),
          ),
        ),
        child: Column(
          children: [
            Container(
              height: 14.56,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
            ),
            Container(
              height: 45.76,
              padding: EdgeInsets.symmetric(horizontal: 24.96),
              child: Stack(
                children: [
                  Center(
                    child: Text(
                      'Scan',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomSection() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE7E7E7), width: 1)),
        ),
        padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Please stand in a place with a clear light source.',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: Color(0xFF212121).withValues(alpha: 0.6),
              ),
            ),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}