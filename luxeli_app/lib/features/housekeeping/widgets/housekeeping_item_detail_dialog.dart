import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_items_provider.dart';
import 'package:luxeli_app/features/housekeeping/models/housekeeping_model.dart';
import 'package:luxeli_app/shared_widgets/custom_button.dart';

class HousekeepingItemDetailDialog extends StatelessWidget {
  final HousekeepingItem item;
  const HousekeepingItemDetailDialog({super.key, required this.item});

  static void show(BuildContext context, HousekeepingItem item) {
    showDialog(
      context: context,
      builder: (_) => HousekeepingItemDetailDialog(item: item),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HousekeepingItemsProvider>(context);
    final quantity = provider.selectedItems[item.id] ?? 0;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                child: _buildImage(item.imageUrl),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, size: 20),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    fontFamily: "Fustat",
                    color: Color(0xFF111111),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item.category,
                  style: const TextStyle(
                    fontSize: 14,
                    fontFamily: "Fustat",
                    color: Color(0xFF9EA3A8),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item.category,
                  style: const TextStyle(
                    fontSize: 14,
                    fontFamily: "Fustat",
                    color: Color(0xFF9EA3A8),
                  ),
                ),
                if (item.description != null &&
                    item.description!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    item.description!,
                    style: const TextStyle(
                      fontSize: 14,
                      fontFamily: "Fustat",
                      color: Color(0xFF555555),
                      height: 1.4,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Quantity",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        fontFamily: "Fustat",
                      ),
                    ),
                    Row(
                      children: [
                        _buildActionBtn(
                          icon: Icons.remove,
                          onTap: () => provider.updateItemQuantity(item.id, -1),
                          color: const Color(0xFFF6F7F8),
                          iconColor: const Color(0xFF8A9096),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            quantity.toString().padLeft(2, '0'),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              fontFamily: "Fustat",
                            ),
                          ),
                        ),
                        _buildActionBtn(
                          icon: Icons.add,
                          onTap: () => provider.updateItemQuantity(item.id, 1),
                          color: const Color(0xFF1B3B61),
                          iconColor: Colors.white,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                CustomButton(
                  onPressed: () => Navigator.pop(context),
                  label: "Update quantity",
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionBtn({
    required IconData icon,
    required VoidCallback onTap,
    required Color color,
    required Color iconColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: Icon(icon, size: 20, color: iconColor),
      ),
    );
  }

  Widget _buildImage(String imageUrl) {
    if (imageUrl.startsWith('data:image')) {
      try {
        final base64String = imageUrl.split(',').last;
        return Image.memory(
          base64Decode(base64String),
          height: 200,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
        );
      } catch (e) {
        return _buildPlaceholder();
      }
    }

    return Image.network(
      imageUrl,
      height: 200,
      width: double.infinity,
      fit: BoxFit.cover,
      headers: const {
        'User-Agent':
            'Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/114.0.0.0 Mobile Safari/537.36',
        'Accept': '*/*',
        'Referer': 'https://png.pngtree.com/',
      },
      errorBuilder: (context, error, stackTrace) {
        debugPrint('Image Load Error for $imageUrl: $error');
        return _buildPlaceholder();
      },
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      height: 200,
      width: double.infinity,
      color: Colors.grey[200],
      child: const Center(
        child: Icon(Icons.cleaning_services, color: Colors.grey, size: 40),
      ),
    );
  }
}
