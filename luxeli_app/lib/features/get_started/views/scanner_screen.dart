import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:luxeli_app/features/scanner/providers/qr_scanner_provider.dart';
import 'package:luxeli_app/core/utils/app_logger.dart';

import 'package:luxeli_app/features/get_started/views/confirm_info_screen.dart';
import 'package:luxeli_app/features/get_started/views/case_2.dart';
import '../widgets/scanner_frame.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  late MobileScannerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      facing: CameraFacing.back,
      torchEnabled: false,
      autoStart: true,
    );

    // Activate scanning immediately when screen loads
    // Activate scanning immediately when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<QRScannerProvider>().startScanning();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Consumer<QRScannerProvider>(
          builder: (context, provider, child) {
            // Navigate to result screen on success
            if (provider.scanStatus == ScanStatus.success) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                // If room is occupied OR we have guest data, go to confirm screen
                if (provider.isRoomOccupied || provider.assignedGuest != null) {
                  Navigator.of(context)
                      .push(
                        MaterialPageRoute(
                          builder: (_) => const ConfirmInfoScreen(),
                        ),
                      )
                      .then((_) {
                        // Reset and restart with a slight delay to prevent UI glitches
                        Future.delayed(const Duration(milliseconds: 500), () {
                          if (mounted) {
                            provider.resetScanner();
                            provider.startScanning();
                            _controller.start();
                          }
                        });
                      });
                } else {
                  // Room is empty or available
                  Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const Case2()))
                      .then((_) {
                        Future.delayed(const Duration(milliseconds: 500), () {
                          if (mounted) {
                            provider.resetScanner();
                            provider.startScanning();
                            _controller.start();
                          }
                        });
                      });
                }
              });
            }
            return Stack(
              children: [
                // 1. Camera Layer (always visible but active mainly during scanning)
                _buildCameraLayer(context, provider),

                // 2. Overlay Layer (Scanner frame, dimming)
                _buildOverlayLayer(context, provider),

                // 3. Content Layer (Results, Errors, Loading)
                _buildContentLayer(context, provider),

                // 4. Top Bar
                _buildTopBar(context),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCameraLayer(BuildContext context, QRScannerProvider provider) {
    // Keep camera visible as long as we are on this screen
    // This prevents the 'blank screen' during processing or error
    return MobileScanner(
      controller: _controller,
      onDetect: (capture) {
        final List<Barcode> barcodes = capture.barcodes;
        for (final barcode in barcodes) {
          if (barcode.rawValue != null) {
            AppLogger.log('Scanner detected code: ${barcode.rawValue}');

            if (!provider.isScanning) {
              AppLogger.log(
                'Ignoring scan: Provider is not in isScanning=true mode (current status: ${provider.scanStatus})',
              );
              return;
            }

            provider.processQRCode(barcode.rawValue!);
            break;
          }
        }
      },
      errorBuilder: (context, error, child) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error, color: Colors.white, size: 40),
              const SizedBox(height: 16),
              Text(
                'Camera Error: ${error.errorCode}',
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOverlayLayer(BuildContext context, QRScannerProvider provider) {
    if (provider.isScanning || provider.scanStatus == ScanStatus.processing) {
      return Center(child: ScannerFrame());
    }
    return Container(
      color: Colors.black54,
    ); // Dim background when showing results
  }

  Widget _buildContentLayer(BuildContext context, QRScannerProvider provider) {
    // Loading State
    if (provider.isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 16),
            Text(
              'Processing...',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    // Error State - Hiding error UI as per user request
    if (provider.errorMessage != null) {
      // Log the error for the user to see in debugger since UI is silent
      AppLogger.log('Scan Error Encountered: ${provider.errorMessage}');

      // Reset and restart scanning immediately
      WidgetsBinding.instance.addPostFrameCallback((_) {
        provider.clearError();
        provider.startScanning();
      });
      return const SizedBox.shrink();
    }

    // Default return
    return const SizedBox.shrink();
  }

  Widget _buildTopBar(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.black45,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              const Spacer(),
              // Can add flash toggle here if needed
            ],
          ),
        ),
      ),
    );
  }
}
