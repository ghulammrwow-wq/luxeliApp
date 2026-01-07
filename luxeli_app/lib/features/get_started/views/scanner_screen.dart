import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:luxeli_app/features/scanner/providers/qr_scanner_provider.dart';
import 'package:luxeli_app/features/scanner/widgets/room_status_card.dart';
import 'package:luxeli_app/features/scanner/widgets/guest_info_card.dart';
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
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Consumer<QRScannerProvider>(
          builder: (context, provider, child) {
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
    if (!provider.isScanning && provider.scanStatus != ScanStatus.processing) {
      // Create a blurred or dimmed effect when not scanning
      return Container(color: Colors.black);
    }

    return MobileScanner(
      controller: _controller,
      onDetect: (capture) {
        if (!provider.isScanning) return;

        final List<Barcode> barcodes = capture.barcodes;
        for (final barcode in barcodes) {
          if (barcode.rawValue != null) {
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

    // Error State
    if (provider.errorMessage != null) {
      return Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 32),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              Text(
                'Scan Error',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                provider.errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black87),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => provider.startScanning(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Try Again'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Success State - Room Available
    if (provider.scanStatus == ScanStatus.success && provider.isRoomAvailable) {
      return Center(
        child: SingleChildScrollView(
          child: RoomStatusCard(
            room: provider.scannedRoom!,
            onScanAgain: () => provider.startScanning(),
          ),
        ),
      );
    }

    // Success State - Room Occupied (Show Guest Info)
    if (provider.scanStatus == ScanStatus.success && provider.hasGuestData) {
      return Center(
        child: SingleChildScrollView(
          child: GuestInfoCard(
            guest: provider.assignedGuest!,
            onScanAgain: () => provider.startScanning(),
          ),
        ),
      );
    }

    // Success State - Room Occupied BUT No Guest Data (Edge Case)
    if (provider.scanStatus == ScanStatus.success &&
        provider.isRoomOccupied &&
        !provider.hasGuestData) {
      return Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 32),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.meeting_room, color: Colors.orange, size: 48),
              const SizedBox(height: 16),
              Text(
                'Room Occupied',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.orange,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'This room is marked as occupied, but no guest information is currently available.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black87),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => provider.startScanning(),
                  child: const Text('Scan Another Room'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Default/Standby Instructions (only when scanning)
    if (provider.isScanning) {
      return Positioned(
        bottom: 0,
        left: 0,
        right: 0,
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Scan QR Code',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Please align the QR code within the frame to scan room details.',
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      );
    }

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
