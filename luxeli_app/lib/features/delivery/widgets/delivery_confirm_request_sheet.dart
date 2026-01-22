import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/delivery/models/delivery_model.dart';
import 'package:luxeli_app/features/delivery/providers/delivery_provider.dart';
import 'package:luxeli_app/features/bookings/views/booking_screen.dart'; // For BookingBottomSheetHeader and BookingStepIndicator
import 'package:luxeli_app/shared_widgets/custom_text_field.dart';
import 'package:luxeli_app/shared_widgets/custom_button.dart';

class DeliveryConfirmRequestSheet extends StatelessWidget {
  const DeliveryConfirmRequestSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const DeliveryConfirmRequestSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DeliveryProvider>();
    final cartItems = provider.cart.values.toList();

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.95,
      child: Column(
        children: [
          const BookingBottomSheetHeader(title: "Confirm order"),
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
                    title: "Check items",
                    subtitle:
                        "Review your selected items and complete your order.",
                    step: 2,
                  ),
                  const SizedBox(height: 24),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFF1F1F1),
                  ),
                  const SizedBox(height: 24),

                  ...cartItems.map(
                    (cartItem) => Container(
                      margin: const EdgeInsets.only(bottom: 12),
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
                            child: Image.network(
                              cartItem.item.image,
                              width: 64,
                              height: 64,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                    width: 64,
                                    height: 64,
                                    color: Colors.grey.shade200,
                                    child: const Icon(
                                      Icons.broken_image,
                                      size: 20,
                                      color: Colors.grey,
                                    ),
                                  ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  cartItem.item.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    fontFamily: "Fustat",
                                    color: Color(0xFF111111),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "Quantity: ${cartItem.quantity}",
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF9EA3A8),
                                    fontFamily: "Fustat",
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            "${cartItem.total.toStringAsFixed(0)}\$",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              fontFamily: "Fustat",
                              color: Color(0xFF55C8F5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const Divider(height: 48, thickness: 1),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Total Price",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: "Fustat",
                        ),
                      ),
                      Text(
                        "${provider.cartTotal.toStringAsFixed(0)}\$",
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          fontFamily: "Fustat",
                          color: Color(0xFF0B2F64),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),
                  const Text(
                    "Schedule delivery",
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
                              : DateFormat(
                                  'dd/MM/yyyy',
                                ).format(provider.selectedDate!),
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
                    onPressed: () async {
                      if (cartItems.isNotEmpty) {
                        final selectedRest = provider.restaurants.firstWhere(
                          (r) => r['id'] == provider.selectedRestaurantId,
                          orElse: () => provider.restaurants.first,
                        );
                        final newRequest = DeliveryRequest(
                          id: "DEL-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}",
                          restaurantName: selectedRest['name']!,
                          items: List.from(cartItems),
                          totalPrice: provider.cartTotal,
                          deliveryDate: provider.selectedDate ?? DateTime.now(),
                          timeSlot:
                              provider.selectedTime?.format(context) ?? "ASAP",
                          status: "Pending",
                          customerNotes: "",
                          createdAt: DateTime.now(),
                          updatedAt: DateTime.now(),
                        );
                        await provider.addRequest(newRequest);
                        if (!context.mounted) return;
                        Navigator.pop(context);
                      }
                    },
                    label: "Send order",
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
