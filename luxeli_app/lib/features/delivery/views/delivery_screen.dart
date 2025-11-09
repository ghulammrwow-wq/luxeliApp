import 'package:flutter/material.dart';

class ItemsNeededSheet extends StatefulWidget {
  const ItemsNeededSheet({super.key});

  @override
  State<ItemsNeededSheet> createState() => _ItemsNeededSheetState();
}

class _ItemsNeededSheetState extends State<ItemsNeededSheet> {
  final List<String> categories = ['All', 'Bathroom', 'Bedroom', 'Kitchen'];
  int selectedCategory = 0;
  final List<_Item> items = List.generate(
    8,
    (i) => _Item(
      title: ['Electric Kettle', 'Extra Pillow', 'Scissors', 'Trash Bin', 'Towels', 'Iron', 'Hair Dryer', 'Shampoo'][i % 8],
      subtitle: [
        'Enjoy a warm drink anytime during your stay.',
        'Add more comfort to your bed with an extra soft pillow.',
        'Useful for opening packages or quick personal use.',
        'Keep your room clean and tidy with an extra bin.',
        'Soft and absorbent towels for your use.',
        'Perfect for quick touch-ups.',
        'Dry hair fast with this compact dryer.',
        'Essentials for a fresh shower.'
      ][i % 8],
      imageUrl: 'https://via.placeholder.com/200?text=Item+${i + 1}',
    ),
  );
  final Set<int> selected = {};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Container(
        height: MediaQuery.of(context).size.height * 0.9,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(width: 44), // mirror close button spacing
                Text(
                  'Items needed',
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Select the items you need for your room or stay.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 18),

            // Items label + search
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Items', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {},
                ),
              ],
            ),

            const SizedBox(height: 8),
            // Categories
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  final bool active = i == selectedCategory;
                  return GestureDetector(
                    onTap: () => setState(() => selectedCategory = i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: active ? Colors.grey.shade200 : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Text(
                        categories[i],
                        style: TextStyle(color: active ? Colors.black : Colors.grey.shade700),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            // Grid of item cards
            Expanded(
              child: GridView.builder(
                padding: EdgeInsets.zero,
                itemCount: items.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisExtent: 220,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemBuilder: (context, idx) {
                  final it = items[idx];
                  final isSelected = selected.contains(idx);
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8)],
                    ),
                    child: Stack(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Image area
                              SizedBox(
                                height: 100,
                                width: double.infinity,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.network(it.imageUrl, fit: BoxFit.cover),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(it.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 6),
                              Expanded(
                                child: Text(
                                  it.subtitle,
                                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Add button
                        Positioned(
                          right: 12,
                          bottom: 12,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                if (isSelected) selected.remove(idx);
                                else selected.add(idx);
                              });
                            },
                            child: CircleAvatar(
                              radius: 20,
                              backgroundColor: isSelected ? Colors.blue : Colors.white,
                              child: Icon(
                                isSelected ? Icons.check : Icons.add,
                                color: isSelected ? Colors.white : Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Bottom action bar
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Text('${selected.length} Items selected', style: const TextStyle(fontWeight: FontWeight.w600)),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: selected.isEmpty ? null : () {/* request action */},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo[900],
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Request items'),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class _Item {
  final String title;
  final String subtitle;
  final String imageUrl;
  _Item({required this.title, required this.subtitle, required this.imageUrl});
}

class LaundryTile extends StatelessWidget {
  const LaundryTile({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => const ItemsNeededSheet(),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        child: Row(
          children: [
            Icon(Icons.local_laundry_service, size: 28),
            const SizedBox(width: 12),
            const Text('Laundry', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}