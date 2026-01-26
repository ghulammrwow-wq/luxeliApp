class DeliveryItem {
  final String id;
  final String name;
  final String image;
  final String description;
  final double price;
  final String category;
  final String restaurantId;

  DeliveryItem({
    required this.id,
    required this.name,
    required this.image,
    required this.description,
    required this.price,
    required this.category,
    required this.restaurantId,
  });

  factory DeliveryItem.fromJson(Map<String, dynamic> json) {
    return DeliveryItem(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      name:
          (json['name'] ??
                  json['title'] ??
                  json['itemName'] ??
                  json['dishName'] ??
                  '')
              .toString(),
      image: (json['image'] ?? json['imageUrl'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      price: (json['price'] ?? json['itemPrice'] ?? 0).toDouble(),
      category: (json['category'] ?? 'All').toString(),
      restaurantId: (json['restaurantId'] ?? '').toString(),
    );
  }
}

class CartItem {
  final DeliveryItem item;
  int quantity;

  CartItem({required this.item, this.quantity = 1});

  double get total => item.price * quantity;
}

class DeliveryRequest {
  final String id;
  final String restaurantName;
  final List<CartItem> items;
  final double totalPrice;
  final DateTime deliveryDate;
  final String timeSlot;
  final String status;
  final String customerNotes;
  final DateTime createdAt;
  final DateTime updatedAt;

  DeliveryRequest({
    required this.id,
    required this.restaurantName,
    required this.items,
    required this.totalPrice,
    required this.deliveryDate,
    required this.timeSlot,
    required this.status,
    required this.customerNotes,
    required this.createdAt,
    required this.updatedAt,
  });
}
