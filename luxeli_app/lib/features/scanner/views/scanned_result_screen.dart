import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/qr_scanner_provider.dart';
import '../widgets/room_status_card.dart';
import '../widgets/guest_info_card.dart';

class ScannedResultScreen extends StatelessWidget {
  const ScannedResultScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Result'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Reset scanner when going back so user can scan again immediately
            context.read<QRScannerProvider>().resetScanner();
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Consumer<QRScannerProvider>(
        builder: (context, provider, child) {
          if (provider.hasGuestData) {
            return SingleChildScrollView(
              child: GuestInfoCard(
                guest: provider.assignedGuest!,
                onScanAgain: () {
                  provider.resetScanner();
                  Navigator.of(context).pop();
                },
              ),
            );
          } else if (provider.isRoomAvailable) {
            return SingleChildScrollView(
              child: RoomStatusCard(
                room: provider.scannedRoom!,
                onScanAgain: () {
                  provider.resetScanner();
                  Navigator.of(context).pop();
                },
              ),
            );
          } else if (provider.isRoomOccupied && !provider.hasGuestData) {
            return _buildNoGuestDataState(context, provider);
          } else {
            // Fallback or Error state if accessed incorrectly
            return const Center(child: Text('No result data available'));
          }
        },
      ),
    );
  }

  Widget _buildNoGuestDataState(
    BuildContext context,
    QRScannerProvider provider,
  ) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 32),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 10,
            ),
          ],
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
            const Text(
              'This room is marked as occupied, but no guest information is currently available.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black87),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  provider.resetScanner();
                  Navigator.of(context).pop();
                },
                child: const Text('Scan Another Room'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
