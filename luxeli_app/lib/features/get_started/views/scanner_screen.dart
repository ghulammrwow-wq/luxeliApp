import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';
import '../providers/app_provider.dart';
import '../providers/scanner_provider.dart';
import '../widgets/scanner_frame.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _cameraInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras != null && _cameras!.isNotEmpty) {
        _controller = CameraController(
          _cameras![0], // Use the first camera (usually back camera)
          ResolutionPreset.medium,
        );
        
        await _controller!.initialize();
        setState(() {
          _cameraInitialized = true;
        });
      }
    } catch (e) {
      print('Error initializing camera: $e');
      setState(() {
        _cameraInitialized = true;
      });
    }
  }

  Future<void> _startBarcodeScanning() async {
    if (_controller == null) return;
    
    final scannerProvider = context.read<ScannerProvider>();
    scannerProvider.setScanning(true);
    
    // In a real implementation, we would start the barcode scanner here
    // For now, we'll keep the existing simulation
    Future.delayed(Duration(seconds: 2), () {
      if (mounted) {
        // Simulate successful scan with the new data format
        scannerProvider.setScannedData(
          '{"roomNumber":"#02","resident":"hashmi","residentPhoneNo":"","checkIn":"12 déc. 2010, 12:33","checkOut":"12 déc. 2020, 00:11"}'
        );
        // Simulate processing delay
        Future.delayed(Duration(milliseconds: 500), () {
          scannerProvider.triggerScanCompletion();
        });
      }
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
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
                // Camera view or mock view
                _cameraInitialized 
                  ? (_controller != null && _controller!.value.isInitialized
                      ? CameraPreview(_controller!)
                      : _buildMockCameraView())
                  : _buildMockCameraView(),
                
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
                if (!scannerProvider.isScanning)
                  _buildScanButton(scannerProvider),

                // Bottom section
                _buildBottomSection(),
              ],
            );
          },
        ),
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
                  },
                  child: Text(
                    'Try Again',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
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

  Widget _buildMockCameraView() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.brown,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.camera_alt, size: 100, color: Colors.white38),
            SizedBox(height: 20),
            Text(
              'Camera Initializing...',
              style: TextStyle(color: Colors.white70, fontSize: 24),
            ),
            SizedBox(height: 10),
            Text(
              'Please wait while we access your camera',
              style: TextStyle(color: Colors.white54, fontSize: 16),
            ),
          ],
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