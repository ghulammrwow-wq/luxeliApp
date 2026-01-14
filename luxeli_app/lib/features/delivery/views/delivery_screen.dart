import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:luxeli_app/core/constants/app_svg_icons.dart';
import 'package:luxeli_app/shared_widgets/service_header.dart';
import 'package:luxeli_app/shared_widgets/custom_svg_icon.dart';
import 'package:luxeli_app/shared_widgets/custom_button.dart';
import 'package:luxeli_app/shared_widgets/custom_text_field.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/delivery/providers/delivery_provider.dart';
import 'package:luxeli_app/features/delivery/widgets/delivery_request_list.dart';
import 'package:luxeli_app/features/delivery/models/delivery_model.dart';
import 'package:luxeli_app/core/constants/app_images.dart';
import 'package:luxeli_app/features/bookings/views/booking_screen.dart'; // Reusing Header and Step Indicator

class DeliveryScreen extends StatelessWidget {
  const DeliveryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final deliveryProvider = Provider.of<DeliveryProvider>(context);

    const Color themeHeaderColor = Color(0xFFF6F7F8);

    return Scaffold(
      backgroundColor: themeHeaderColor,
      body: SafeArea(
        child: Column(
          children: [
            ServiceHeader(
              backTitle: "Delivery",
              title: "Delivery service",
              description: "Room service delivery at your doorstep.",
              imagePath: AppImages.deliveryHeader,
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Requests',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              fontFamily: "Fustat",
                              color: Color(0xFF333333),
                            ),
                          ),
                          Container(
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
                        ],
                      ),
                    ),
                    Expanded(
                      child: deliveryProvider.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : deliveryProvider.requests.isNotEmpty
                          ? DeliveryRequestList(
                              requests: deliveryProvider.requests,
                            )
                          : _buildNoRequestsState(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          onPressed: () {
            DeliveryServiceListSheet.show(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0A3B78),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: const Text(
            'Add new request',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: "Fustat",
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNoRequestsState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFE3F2F4),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFD9EEFB), width: 2),
            ),
            child: const CustomSvgIcon(
              assetPath: AppSvgIcons.blueSpecial,
              height: 22,
              width: 22,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No delivery requests available',
            style: TextStyle(
              fontSize: 16,
              fontFamily: "Fustat",
              color: Color(0xFF9E9E9E),
            ),
          ),
        ],
      ),
    );
  }
}

class DeliveryServiceListSheet extends StatefulWidget {
  const DeliveryServiceListSheet({super.key});

  static void show(BuildContext context) {
    context.read<DeliveryProvider>().resetFlow();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const DeliveryServiceListSheet(),
    );
  }

  @override
  State<DeliveryServiceListSheet> createState() =>
      _DeliveryServiceListSheetState();
}

class _DeliveryServiceListSheetState extends State<DeliveryServiceListSheet> {
  bool _isSearchVisible = false;
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = "Popular";

  final List<String> categories = [
    "Popular",
    "Starter",
    "Main Dish",
    "Desserts",
    "Drinks",
  ];

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<DeliveryProvider>(context);

    // Filter items by restaurant
    final filteredItems = provider.menuItems.where((item) {
      return item.restaurantId ==
          (provider.selectedRestaurantId ?? provider.restaurants.first['id']);
    }).toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      child: Column(
        children: [
          const BookingBottomSheetHeader(title: "Order delivery"),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BookingStepIndicator(
                    title: "Select items",
                    subtitle: "Choose your favorite dishes from the menu.",
                    step: 1,
                  ),
                  const SizedBox(height: 24),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFF1F1F1),
                  ),
                  const SizedBox(height: 24),

                  // Restaurant Dropdown & Search Row
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF6F7F8),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value:
                                  provider.selectedRestaurantId ??
                                  provider.restaurants.first['id'],
                              icon: const Icon(
                                Icons.keyboard_arrow_down,
                                color: Color(0xFF333333),
                              ),
                              items: provider.restaurants.map((rest) {
                                return DropdownMenuItem<String>(
                                  value: rest['id'],
                                  child: Text(
                                    rest['name']!,
                                    style: const TextStyle(
                                      fontFamily: "Fustat",
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF111111),
                                    ),
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) provider.selectRestaurant(val);
                                setState(() {
                                  _selectedCategory =
                                      "Popular"; // Reset category on restaurant change
                                });
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _isSearchVisible = !_isSearchVisible;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(
                            color: Color(0xFFF6F7F8),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.search,
                            size: 24,
                            color: Color(0xFF333333),
                          ),
                        ),
                      ),
                    ],
                  ),

                  if (_isSearchVisible) ...[
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: "Search menu",
                      hintText: "Enter dish name...",
                      controller: _searchController,
                      onChanged: (val) {},
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Categories scroll
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: categories.map((cat) {
                        final isSelected = _selectedCategory == cat;
                        return Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _selectedCategory = cat),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFF0B2F64)
                                    : const Color(0xFFF6F7F8),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                cat,
                                style: TextStyle(
                                  fontFamily: "Fustat",
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFF666666),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 24),

                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.72,
                        ),
                    itemCount: filteredItems.length,
                    itemBuilder: (context, index) {
                      final item = filteredItems[index];
                      return DeliveryServiceCard(item: item);
                    },
                  ),
                ],
              ),
            ),
          ),
          // Bottom Bar for selection summary
          if (provider.cartCount > 0)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0B2F64),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "${provider.cartCount}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontFamily: "Fustat",
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    "Items selected",
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: "Fustat",
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF666666),
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: 150,
                    child: CustomButton(
                      onPressed: () {
                        Navigator.pop(context);
                        DeliveryConfirmRequestSheet.show(context);
                      },
                      label: "Continue",
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class DeliveryServiceCard extends StatelessWidget {
  final DeliveryItem item;
  const DeliveryServiceCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<DeliveryProvider>(context);
    final quantity = provider.getItemQuantity(item.id);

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
                    item.image,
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
                      "${item.price.toStringAsFixed(0)}\$",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        fontFamily: "Fustat",
                      ),
                    ),
                  ),
                ),
                // Plus icon overlay
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () => provider.addToCart(item),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.add,
                        color: Color(0xFF0B2F64),
                        size: 18,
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
                  item.name,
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
                  maxLines: 1,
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
            child: quantity == 0
                ? SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => provider.addToCart(item),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFE9EAEC)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      child: const Text(
                        "Add",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          fontFamily: "Fustat",
                          color: Color(0xFF333333),
                        ),
                      ),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => provider.removeFromCart(item.id),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFE9EAEC)),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(Icons.remove, size: 16),
                        ),
                      ),
                      Text(
                        "$quantity",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: "Fustat",
                        ),
                      ),
                      GestureDetector(
                        onTap: () => provider.addToCart(item),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0B2F64),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.add,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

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
    final provider = Provider.of<DeliveryProvider>(context);
    final cartItems = provider.cart.values.toList();

    return Container(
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
                            child: Image.asset(
                              cartItem.item.image,
                              width: 64,
                              height: 64,
                              fit: BoxFit.cover,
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
                    onPressed: () {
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
                        provider.addRequest(newRequest).then((_) {
                          Navigator.pop(context);
                        });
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
