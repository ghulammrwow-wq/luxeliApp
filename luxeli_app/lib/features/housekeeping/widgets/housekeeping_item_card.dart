import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:provider/provider.dart';
import 'package:luxeli_app/features/housekeeping/providers/housekeeping_items_provider.dart';
import 'package:luxeli_app/features/housekeeping/models/housekeeping_model.dart';
import 'package:luxeli_app/features/housekeeping/widgets/housekeeping_item_detail_dialog.dart';

class HousekeepingItemCard extends StatelessWidget {
  final HousekeepingItem item;
  const HousekeepingItemCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HousekeepingItemsProvider>(context);
    final isHighlighted = provider.highlightedItemId == item.id;

    return GestureDetector(
      onTap: () {
        HousekeepingItemDetailDialog.show(context, item);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isHighlighted
                ? const Color(0xFFCD3C14)
                : const Color(0xFFF1F1F1),
            width: isHighlighted ? 2 : 1,
          ),
        
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[100], // Grey outer shell
                    border: Border.all(color: const Color(0xFF000000)),
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                  ),
                  child: Stack(
                    children: [
                      Center( // Center the image
                        child: Container(
                          width: 60, // Small image size
                          height: 60,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: _buildImage(item.imageUrl),
                          ),
                        ),
                      ),
                      
                      Positioned(
                        bottom: 8,
                        right: 14,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.add,
                            color: Colors.black,
                            size: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      fontFamily: "Fustat",
                      color: Color(0xFF111111),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (item.description != null &&
                      item.description!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      item.description!,
                      style: const TextStyle(
                        fontSize: 10,
                        fontFamily: "Fustat",
                        color: Color(0xFF8A9096),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                 
                ],
              ),
            ),
          ],
        ),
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
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: Icon(icon, size: 16, color: iconColor),
      ),
    );
  }

  Widget _buildImage(String imageUrl) {
    // 1. Handle Base64 Image
    if (imageUrl.startsWith('data:image')) {
      try {
        final base64String = imageUrl.split(',').last;
        return Image.memory(
          base64Decode(base64String),
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
        );
      } catch (e) {
        return _buildPlaceholder();
      }
    }

    // 2. Handle Network Image with Headers (to bypass 403)
    return Image.network(
      imageUrl,
      width: double.infinity,
      fit: BoxFit.contain,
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
     decoration: BoxDecoration(
       color: Colors.grey[200],
       borderRadius: BorderRadius.circular(16),
     ),
     
      child: const Center(
        child: Icon(Icons.cleaning_services, color: Colors.grey, size: 40),
      ),
    );
  }
}
