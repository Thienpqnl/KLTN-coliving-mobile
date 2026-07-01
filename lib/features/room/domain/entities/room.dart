class RoomEntity {
  final String id;
  final String name;
  final String? description;
  final int price;
  final String address;
  final double? latitude;
  final double? longitude;
  final List<dynamic> images;
  final List<dynamic> amenities;
  final String? status;
  final double rating;
  final int area;
  final int reviewCount;
  final String? hostId;

  RoomEntity({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    required this.address,
    this.latitude,
    this.longitude,
    required this.images,
    required this.area,
    required this.amenities,
    this.status,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.hostId,
  });

  bool get hasLocation => latitude != null && longitude != null;
}
