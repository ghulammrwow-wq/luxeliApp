class Booking {
  final String id;
  final String serviceId;
  final String serviceName;
  final String serviceImage;
  final String serviceDescription;
  final double price;
  final DateTime bookingDate;
  final String timeSlot;
  final String customerNotes;
  final String status;
  final String category;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? location;

  Booking({
    required this.id,
    required this.serviceId,
    required this.serviceName,
    required this.serviceImage,
    required this.serviceDescription,
    required this.price,
    required this.bookingDate,
    required this.timeSlot,
    required this.customerNotes,
    required this.status,
    required this.category,
    required this.createdAt,
    required this.updatedAt,
    this.location,
  });

  // Create a Booking from JSON
  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      serviceId: (json['serviceId'] ?? json['_id'] ?? '').toString(),
      serviceName: (json['serviceName'] ?? json['name'] ?? '').toString(),
      serviceImage: (json['serviceImage'] ?? json['image'] ?? '').toString(),
      serviceDescription:
          (json['serviceDescription'] ?? json['description'] ?? '').toString(),
      price: (json['price'] ?? json['servicePrice'] ?? 0).toDouble(),
      bookingDate: json['bookingDate'] != null
          ? DateTime.parse(json['bookingDate'])
          : (json['startDate'] != null
                ? DateTime.parse(json['startDate'])
                : DateTime.now()),
      timeSlot: (json['timeSlot'] ?? '').toString(),
      customerNotes: (json['customerNotes'] ?? '').toString(),
      status: (json['status'] ?? 'Pending').toString(),
      category: (json['category'] ?? 'All').toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
      location: (json['serviceLocation'] ?? json['location'])?.toString(),
    );
  }

  // Convert a Booking to JSON
  Map<String, dynamic> toJson({String? partnerId}) {
    return {
      'id': id,
      'serviceId': serviceId,
      'name': serviceName, // Backend expects 'name'
      'serviceName': serviceName,
      'category':
          (category.toLowerCase().contains('club') ||
              category.toLowerCase().contains('spa'))
          ? 'spa/clubs'
          : 'restaurant', // Backend expects mapped enum value
      'description': serviceDescription, // Backend expects 'description'
      'serviceDescription': serviceDescription,
      'serviceImage': serviceImage,
      'price': price,
      'servicePrice': price, // Backend expects 'servicePrice'
      'bookingDate': bookingDate.toIso8601String(),
      'startDate': bookingDate.toIso8601String(), // Backend expects 'startDate'
      'endDate': bookingDate.toIso8601String(), // Backend expects 'endDate'
      'reservationDate': bookingDate
          .toIso8601String(), // Backend expects 'reservationDate'
      'timeSlot': timeSlot,
      'reservationTime': timeSlot, // Backend expects 'reservationTime'
      'customerNotes': customerNotes,
      'status': status,
      'serviceLocation':
          location ?? 'Online', // Backend expects 'serviceLocation'
      'location': location ?? 'Online',
      'partnerId': partnerId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
