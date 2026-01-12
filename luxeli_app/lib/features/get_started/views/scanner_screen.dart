import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:luxeli_app/features/scanner/providers/qr_scanner_provider.dart';

import 'package:luxeli_app/features/get_started/views/confirm_your_information.dart';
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
      backgroundColor: Colors.white,
      body: Consumer<QRScannerProvider>(
        builder: (context, provider, child) {
          // Navigation Logic
          if (provider.scanStatus == ScanStatus.success) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              // Determine which screen to push
              final Widget nextScreen =
                  (provider.isRoomOccupied || provider.assignedGuest != null)
                  ? const ConfirmInfoScreen()
                  : const Case2();

              // Set status to idle to stop navigation loop
              provider.setIdle();

              // Close the bottom sheet first
              Navigator.of(context).pop();

              // Then push the next screen
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => nextScreen)).then((_) {
                // Reset when coming back (though sheet is closed, so this might not be reachable contextually unless re-opened)
                provider.resetScanner();
              });
            });
          }

          return Column(
            children: [
              // 1. Header
              _buildHeader(context),
              Divider(),

              // 2. Scanner Body
              Expanded(
                child: Stack(
                  children: [
                    _buildCameraLayer(context, provider),
                    _buildOverlayLayer(context, provider),
                    _buildContentLayer(context, provider),
                  ],
                ),
              ),

              // 3. Footer
              _buildFooter(context),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCameraLayer(BuildContext context, QRScannerProvider provider) {
    return MobileScanner(
      controller: _controller,
      onDetect: (capture) {
        final List<Barcode> barcodes = capture.barcodes;
        for (final barcode in barcodes) {
          if (barcode.rawValue != null) {
            debugPrint('Scanner detected code: ${barcode.rawValue}');

            if (!provider.isScanning) {
              debugPrint(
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
              const Icon(Icons.error, color: Colors.black, size: 40),
              const SizedBox(height: 16),
              Text(
                'Camera Error: ${error.errorCode}',
                style: const TextStyle(color: Colors.black),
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
      color: Colors.black,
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
                color: Colors.black,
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
      debugPrint('Scan Error Encountered: ${provider.errorMessage}');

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

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),
          const Text(
            'Scan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Color(0xFFF5F5F5),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 20, color: Colors.black54),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      width: double.infinity,
      child: Column(
        children: [
          Text(
            'Please stand in a place with a clear light\nsource.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black, fontSize: 14, height: 1.5),
          ),
        ],
      ),
    );
  }
}
