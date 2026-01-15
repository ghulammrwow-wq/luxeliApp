import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:luxeli_app/features/scanner/providers/qr_scanner_provider.dart';
import 'package:luxeli_app/features/get_started/views/confirm_your_information.dart';
import 'package:luxeli_app/features/get_started/views/case_2.dart';
import '../widgets/scanner_frame.dart';

class ScannerScreen extends StatelessWidget {
  const ScannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QRScannerProvider>(context);

    // Start scanning when screen loads (if not already scanning)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!provider.isScanning && provider.scanStatus == ScanStatus.idle) {
        provider.startScanning();
      }
    });

    // Navigation Logic
    if (provider.scanStatus == ScanStatus.success) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final Widget nextScreen =
            (provider.isRoomOccupied || provider.assignedGuest != null)
            ? const ConfirmInfoScreen()
            : const Case2();

        provider.setIdle();
        Navigator.of(context).pop();
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => nextScreen));
      });
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _buildHeader(context),
          const Divider(),
          Expanded(
            child: Stack(
              children: [
                _buildCameraLayer(provider),
                _buildOverlayLayer(provider),
                _buildContentLayer(provider),
              ],
            ),
          ),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildCameraLayer(QRScannerProvider provider) {
    if (provider.controller == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return MobileScanner(
      controller: provider.controller!,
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

  Widget _buildOverlayLayer(QRScannerProvider provider) {
    if (provider.isScanning || provider.scanStatus == ScanStatus.processing) {
      return Center(child: ScannerFrame());
    }
    return Container(color: Colors.black);
  }

  Widget _buildContentLayer(QRScannerProvider provider) {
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

    if (provider.errorMessage != null) {
      debugPrint('Scan Error Encountered: ${provider.errorMessage}');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        provider.clearError();
        provider.startScanning();
      });
      return const SizedBox.shrink();
    }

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
            onTap: () {
              Provider.of<QRScannerProvider>(
                context,
                listen: false,
              ).stopScanning();
              Navigator.of(context).pop();
            },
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

  Widget _buildFooter() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      width: double.infinity,
      child: const Column(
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
