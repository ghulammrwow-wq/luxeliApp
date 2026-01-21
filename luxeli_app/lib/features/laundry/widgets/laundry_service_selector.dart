import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/laundry/providers/laundry_ui_provider.dart';

class LaundryServiceSelector extends StatelessWidget {
  const LaundryServiceSelector({super.key});

  final List<Map<String, dynamic>> services = const [
    {'icon': Icons.local_laundry_service, 'label': 'Wash'},
    {'icon': Icons.checkroom, 'label': 'Wash & Iron'},
    {'icon': Icons.dry_cleaning, 'label': 'Dry Cleaning'},
    {'icon': Icons.bathtub, 'label': 'Duvets'},
    {'icon': Icons.directions_run, 'label': 'Shoes'},
    {'icon': Icons.grid_view, 'label': 'Other'},
  ];

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<LaundryUIProvider>(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(color: Colors.black12, thickness: 0.5),
        const Text(
          'Select your services',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            fontFamily: 'Fustat',
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 1.2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: services.length,
          itemBuilder: (context, index) {
            final service = services[index];
            final selected = uiProvider.selectedService == index;
            return GestureDetector(
              onTap: () => uiProvider.setSelectedService(index),
              child: Container(
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFF56C6FF).withOpacity(
                          0.08,
                        ) // light blue background (8%)
                      : const Color(0xff0000000).withOpacity(0.06),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: selected
                        ? const Color(0xFF56C6FF)
                        : const Color(0xFFEAEAEA),
                    width: selected ? 2 : 1,
                  ),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            service['icon'],
                            size: 32,
                            color: const Color(0xFF0A3B78),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            service['label'],
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                              fontFamily: 'Fustat',
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(
                            color: selected
                                ? const Color(0xFF56C6FF)
                                : const Color(0xFF99A1AF),
                            width: selected ? 1 : 1,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: selected
                            ? const Icon(
                                Icons.circle,
                                size: 8,
                                color: Color(0xFF56C6FF),
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
