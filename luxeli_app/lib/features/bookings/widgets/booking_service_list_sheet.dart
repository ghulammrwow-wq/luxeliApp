import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/bookings/models/booking_model.dart';
import 'package:luxeli_app/features/bookings/providers/booking_provider.dart';
import 'package:luxeli_app/features/bookings/widgets/booking_service_card.dart';
import 'package:luxeli_app/features/bookings/widgets/booking_service_detail_dialog.dart'; // We will create this next
import 'package:luxeli_app/features/bookings/views/booking_screen.dart'; // For BookingBottomSheetHeader and BookingStepIndicator
import 'package:luxeli_app/shared_widgets/custom_text_field.dart';

class BookingServiceListSheet extends StatelessWidget {
  const BookingServiceListSheet({super.key});

  static void show(BuildContext context) {
    context.read<BookingProvider>().resetFlow();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const BookingServiceListSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BookingProvider>(context);

    // Mock services for selection
    final List<Booking> mockServices = [
      Booking(
        id: 'serv-1',
        serviceId: 'serv-1',
        serviceName: 'Spa & Wellness',
        serviceImage:
            'https://images.unsplash.com/photo-1544161515-4ab6ce6db874?auto=format&w=800',
        serviceDescription: 'Relax and rejuvenate with our signature massage.',
        price: 20.0,
        bookingDate: DateTime.now(),
        timeSlot: '10:00 AM',
        customerNotes: '',
        status: 'Available',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Booking(
        id: 'serv-2',
        serviceId: 'serv-2',
        serviceName: 'Fine Dining',
        serviceImage:
            'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?auto=format&w=800',
        serviceDescription: 'Experience culinary excellence at our buffet.',
        price: 0.0,
        bookingDate: DateTime.now(),
        timeSlot: '07:00 PM',
        customerNotes: '',
        status: 'Available',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Booking(
        id: 'serv-3',
        serviceId: 'serv-3',
        serviceName: 'Guided Tours',
        serviceImage:
            'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?auto=format&w=800',
        serviceDescription: 'Explore the hidden gems of the city with us.',
        price: 20.0,
        bookingDate: DateTime.now(),
        timeSlot: '09:00 AM',
        customerNotes: '',
        status: 'Available',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Booking(
        id: 'serv-4',
        serviceId: 'serv-4',
        serviceName: 'Gym Session',
        serviceImage:
            'https://images.unsplash.com/photo-1600334129128-685c5582fd35?auto=format&w=800',
        serviceDescription: 'Keep fit with our state-of-the-art facilities.',
        price: 20.0,
        bookingDate: DateTime.now(),
        timeSlot: '06:00 AM',
        customerNotes: '',
        status: 'Available',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];

    final filteredServices = mockServices.where((service) {
      return provider.searchText.isEmpty ||
          service.serviceName.toLowerCase().contains(
            provider.searchText.toLowerCase(),
          );
    }).toList();

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.9,
      child: Column(
        children: [
          const BookingBottomSheetHeader(title: "Request service"),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BookingStepIndicator(
                    title: "Choose your service",
                    subtitle:
                        "Browse our available options and pick the one that suits your needs.",
                    step: 1,
                  ),
                  const SizedBox(height: 24),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFF1F1F1),
                  ),
                  const SizedBox(height: 24),

                  if (provider.isSearchVisible) ...[
                    CustomTextField(
                      label: "Search service",
                      hintText: "Enter service name...",
                      onChanged: (val) => provider.setSearchText(val),
                    ),
                    const SizedBox(height: 16),
                  ],

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Services",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          fontFamily: "Fustat",
                          color: Color(0xFF111111),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => provider.toggleSearch(),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: Color(0xFFF6F7F8),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.search,
                            size: 20,
                            color: Color(0xFF333333),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildCategoryChip("All", true),
                        _buildCategoryChip("Category", false),
                        _buildCategoryChip("Category", false),
                        _buildCategoryChip("Category", false),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredServices.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.72,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                    itemBuilder: (_, index) {
                      return BookingServiceCard(
                        booking: filteredServices[index],
                        onBook: () {
                          provider.setSelectedBookingTemplate(
                            filteredServices[index],
                          );
                          Navigator.pop(context);
                          BookingServiceDetailDialog.show(context);
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFF1F1F1) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF1F1F1)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          fontFamily: "Fustat",
          color: isSelected ? const Color(0xFF111111) : const Color(0xFF666666),
        ),
      ),
    );
  }
}
