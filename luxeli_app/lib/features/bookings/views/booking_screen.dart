import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/bookings/providers/booking_provider.dart';
import 'package:luxeli_app/features/bookings/models/booking_model.dart';
import 'package:luxeli_app/features/bookings/widgets/booking_service_detail_card.dart';
import 'package:luxeli_app/shared_widgets/custom_button.dart';
import 'package:luxeli_app/shared_widgets/custom_text_field.dart';

class BookingBottomSheetHeader extends StatelessWidget {
  final String title;
  final bool showProgress;
  final VoidCallback? onClose;

  const BookingBottomSheetHeader({
    super.key,
    required this.title,
    this.showProgress = false,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: double.infinity,
              height: 56,
              child: Center(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    fontFamily: "Fustat",
                    color: Color(0xFF111111),
                  ),
                ),
              ),
            ),
            Positioned(
              right: 16,
              child: GestureDetector(
                onTap: onClose ?? () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF6F7F8),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close,
                    size: 20,
                    color: Color(0xFF8A9096),
                  ),
                ),
              ),
            ),
          ],
        ),
        const Divider(height: 1, thickness: 1, color: Color(0xFFF1F1F1)),
      ],
    );
  }
}

class BookingStepIndicator extends StatelessWidget {
  final String title;
  final String subtitle;
  final int step;

  const BookingStepIndicator({
    super.key,
    required this.title,
    required this.subtitle,
    required this.step,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFamily: "Fustat",
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 13,
                  fontFamily: "Fustat",
                  color: Color(0xFF9EA3A8),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 54,
              height: 54,
              child: CircularProgressIndicator(
                value: step / 2,
                strokeWidth: 4,
                color: const Color(0xFF55C8F5),
                backgroundColor: const Color(0xFFEDF1F3),
              ),
            ),
            Text(
              "$step/2",
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                fontFamily: "Fustat",
                color: Color(0xFF333333),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class BookingServiceListSheet extends StatefulWidget {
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
  State<BookingServiceListSheet> createState() =>
      _BookingServiceListSheetState();
}

class _BookingServiceListSheetState extends State<BookingServiceListSheet> {
  bool _isSearchVisible = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    // Mock services for selection
    final List<Booking> mockServices = [
      Booking(
        id: 'serv-1',
        serviceId: 'serv-1',
        serviceName: 'Spa & Wellness',
        serviceImage: 'assets/service.jpg',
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
        serviceImage: 'assets/service.jpg',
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
        serviceImage: 'assets/service.jpg',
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
        serviceImage: 'assets/service.jpg',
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

    return Container(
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
                  if (_isSearchVisible) ...[
                    CustomTextField(
                      label: "Search service",
                      hintText: "Enter service name...",
                      controller: _searchController,
                      onChanged: (val) {},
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
                        onTap: () {
                          setState(() {
                            _isSearchVisible = !_isSearchVisible;
                          });
                        },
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
                    itemCount: mockServices.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.72,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                    itemBuilder: (_, index) {
                      return BookingServiceCard(
                        booking: mockServices[index],
                        onBook: () {
                          context
                              .read<BookingProvider>()
                              .setSelectedBookingTemplate(mockServices[index]);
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

class BookingServiceCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback onBook;
  const BookingServiceCard({
    super.key,
    required this.booking,
    required this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F1F1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  child: Image.asset(
                    booking.serviceImage,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey.shade100,
                      child: const Icon(Icons.broken_image, color: Colors.grey),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: const BoxDecoration(
                      color: Color(0xFFBF0E0E),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(16),
                        bottomRight: Radius.circular(8),
                      ),
                    ),
                    child: Text(
                      "${booking.price.toStringAsFixed(0)}\$",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        fontFamily: "Fustat",
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.serviceName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    fontFamily: "Fustat",
                    color: Color(0xFF111111),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  "Rorem ipsum dolor sit amet, consectetur adipiscing elit...",
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: "Fustat",
                    color: Color(0xFF9EA3A8),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onBook,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0B2F64),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                child: const Text(
                  "Book",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    fontFamily: "Fustat",
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BookingServiceDetailDialog extends StatelessWidget {
  const BookingServiceDetailDialog({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const BookingServiceDetailDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final booking = context.select<BookingProvider, Booking?>(
      (p) => p.selectedBookingTemplate,
    );

    if (booking == null) return const SizedBox.shrink();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BookingBottomSheetHeader(
              title: "Service details",
              showProgress: false,
              onClose: () => Navigator.pop(context),
            ),
            const SizedBox(height: 20),
            BookingServiceDetailCard(booking: booking),
            const SizedBox(height: 24),
            CustomButton(
              onPressed: () {
                context.read<BookingProvider>().nextStep();
                Navigator.pop(context); // Close dialog
                BookingConfirmRequestSheet.show(context);
              },
              label: "Book now",
            ),
          ],
        ),
      ),
    );
  }
}

class BookingConfirmRequestSheet extends StatelessWidget {
  const BookingConfirmRequestSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const BookingConfirmRequestSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookingProvider>();
    final booking = provider.selectedBookingTemplate;

    if (booking == null) return const SizedBox.shrink();

    return Container(
      height: MediaQuery.of(context).size.height * 0.95,
      child: Column(
        children: [
          const BookingBottomSheetHeader(title: "Request service"),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BookingStepIndicator(
                    title: "Confirm your request details",
                    subtitle:
                        "Check your service details and complete your request.",
                    step: 2,
                  ),
                  const SizedBox(height: 24),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFF1F1F1),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFF1F1F1)),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            booking.serviceImage,
                            width: 64,
                            height: 64,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  width: 64,
                                  height: 64,
                                  color: Colors.grey.shade100,
                                ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                booking.serviceName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: "Fustat",
                                  color: Color(0xFF111111),
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                "Rorem ipsum dolor sit amet, consectetur adipiscing elit...",
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF9EA3A8),
                                  fontFamily: "Fustat",
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "${booking.price.toStringAsFixed(0)}\$",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            fontFamily: "Fustat",
                            color: Color(0xFF55C8F5),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    "Schedule section",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontFamily: "Fustat",
                      color: Color(0xFF111111),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2030),
                        initialDate: provider.selectedDate ?? DateTime.now(),
                      );
                      if (date != null) provider.setDate(date);
                    },
                    child: AbsorbPointer(
                      child: CustomTextField(
                        label: "Date",
                        hintText: "Select Date",
                        suffixIcon: const Icon(
                          Icons.calendar_month_outlined,
                          color: Color(0xFF333333),
                        ),
                        controller: TextEditingController(
                          text: provider.selectedDate == null
                              ? ""
                              : "${provider.selectedDate!.day.toString().padLeft(2, '0')}/${provider.selectedDate!.month.toString().padLeft(2, '0')}/${provider.selectedDate!.year}",
                        ),
                        onChanged: (_) {},
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: provider.selectedTime ?? TimeOfDay.now(),
                      );
                      if (time != null) provider.setTime(time);
                    },
                    child: AbsorbPointer(
                      child: CustomTextField(
                        label: "Time",
                        hintText: "Select Time",
                        suffixIcon: const Icon(
                          Icons.access_time,
                          color: Color(0xFF333333),
                        ),
                        controller: TextEditingController(
                          text: provider.selectedTime == null
                              ? ""
                              : provider.selectedTime!.format(context),
                        ),
                        onChanged: (_) {},
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    "Additional notes",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontFamily: "Fustat",
                      color: Color(0xFF111111),
                    ),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: "Note",
                    hintText: "Enter any additional notes...",
                    maxLines: 4,
                    onChanged: (_) {},
                  ),
                  const SizedBox(height: 32),
                  CustomButton(
                    onPressed: () {
                      if (provider.selectedDate != null &&
                          provider.selectedTime != null) {
                        final newBooking = Booking(
                          id: "BK-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}",
                          serviceId: booking.serviceId,
                          serviceName: booking.serviceName,
                          serviceImage: booking.serviceImage,
                          serviceDescription: booking.serviceDescription,
                          price: booking.price,
                          bookingDate: provider.selectedDate!,
                          timeSlot: provider.selectedTime!.format(context),
                          customerNotes: "",
                          status: "Pending",
                          createdAt: DateTime.now(),
                          updatedAt: DateTime.now(),
                        );
                        provider.addBooking(newBooking).then((_) {
                          Navigator.pop(context);
                        });
                      }
                    },
                    label: "Send request",
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
