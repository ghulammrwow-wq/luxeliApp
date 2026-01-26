import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/laundry/providers/laundry_ui_provider.dart';
import 'package:luxeli_app/features/laundry/widgets/laundry_service_selector.dart';
import 'package:luxeli_app/features/laundry/widgets/laundry_unit_counter.dart';
import 'package:luxeli_app/features/laundry/widgets/laundry_schedule_section.dart';
import 'package:luxeli_app/shared_widgets/custom_button.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_provider.dart';
import 'package:luxeli_app/features/housekeeping/models/housekeeping_model.dart';
import 'package:luxeli_app/features/scanner/providers/qr_scanner_provider.dart';
import 'package:luxeli_app/shared_widgets/custom_flushbar.dart';

class RequestLaundryBottomSheet extends StatelessWidget {
  const RequestLaundryBottomSheet({super.key});

  static void show(BuildContext context) {
    context.read<LaundryUIProvider>().reset();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const RequestLaundryBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              _buildHeader(context),
              const Divider(),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  children: [
                    _buildSubtitle(),
                    const SizedBox(height: 8),
                    const LaundryServiceSelector(),
                    const SizedBox(height: 16),
                    const LaundryUnitCounter(),
                    const SizedBox(height: 8),
                    const LaundryScheduleSection(),
                  ],
                ),
              ),
              _buildSubmitButton(context),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Stack(
        children: [
          Center(
            child: const Text(
              'Request Laundry',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                fontFamily: "Poppins",
                color: Colors.black,
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(4),
                child: const Icon(Icons.close, size: 20, color: Colors.black54),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtitle() {
    return const Text(
      'Choose your preferred service and let us handle the rest.',
      style: TextStyle(
        fontSize: 14,
        color: Colors.black54,
        fontFamily: "Poppins",
      ),
      textAlign: TextAlign.start,
    );
  }

  Widget _buildSubmitButton(BuildContext context) {
    return Consumer3<
      LaundryUIProvider,
      HousekeepingProvider,
      QRScannerProvider
    >(
      builder: (context, laundryUI, housekeeping, qr, child) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: CustomButton(
            label: 'Send Request',
            onPressed: () async {
              try {
                final room = qr.scannedRoom;
                // Map service index to label
                final labels = [
                  'Wash',
                  'Wash & Iron',
                  'Dry Cleaning',
                  'Duvets',
                  'Shoes',
                  'Other',
                ];
                final serviceLabel =
                    (laundryUI.selectedService >= 0 &&
                        laundryUI.selectedService < labels.length)
                    ? labels[laundryUI.selectedService]
                    : 'Wash';

                final request = HousekeepingRequest(
                  id: '', // Will be handled by backend
                  serviceType: 'Laundry',
                  requestTime: DateTime.now(),
                  notes:
                      'Priority: ${laundryUI.priority}, Pickup: ${laundryUI.pickupDay}',
                  roomId: room?.roomId,
                  partnerId: room?.partnerId,
                  roomName: room?.roomName ?? 'luxury room',
                  guestName:
                      qr.assignedGuest?.guestName ??
                      room?.guest?.guestName ??
                      'ibraheem',
                  items: {serviceLabel: laundryUI.units},
                );

                await housekeeping.addRequest(request);
                if (context.mounted) {
                  CustomFlushbar.showSuccess(
                    context,
                    title: 'Success',
                    message: 'Laundry request sent successfully',
                  );
                  Navigator.pop(context);
                }
              } catch (e) {
                if (context.mounted) {
                  CustomFlushbar.showError(
                    context,
                    title: 'Error',
                    message: e.toString(),
                  );
                }
              }
            },
          ),
        );
      },
    );
  }
}
