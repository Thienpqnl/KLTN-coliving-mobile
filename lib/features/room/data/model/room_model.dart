import '../../domain/entities/room.dart';

class RoomModel extends RoomEntity {
  RoomModel({
    required super.id,
    required super.name,
    required super.description,
    required super.price,
    required super.address,
    super.latitude,
    super.longitude,
    required super.images,
    required super.amenities,
    required super.area,
    required super.status,
    required super.rating,
    required super.reviewCount,
    required super.hostId,
  });

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    final images = _parseImages(json);
    final amenities = _parseAmenities(json);
    final reviews = json['reviews'] as List<dynamic>? ?? [];

    double rating = 0;
    if (reviews.isNotEmpty) {
      final total = reviews.fold<double>(
        0,
        (sum, item) => sum + ((item as Map)['rating'] as num? ?? 0).toDouble(),
      );
      rating = total / reviews.length;
    }

    return RoomModel(
      id: json['id']?.toString() ?? '',
      name: json['title']?.toString() ?? json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: _parseInt(json['priceValue'] ?? json['price']),
      address: json['address']?.toString() ?? '',
      latitude: _parseDouble(json['latitude']),
      longitude: _parseDouble(json['longitude']),
      images: images,
      area: _parseInt(json['area'] ?? json['area']),
      amenities: amenities,
      status: json['status']?.toString() ?? 'AVAILABLE',
      rating: rating,
      reviewCount: reviews.length,
      hostId:
          json['owner']?['id']?.toString() ?? json['hostId']?.toString() ?? '',
    );
  }

  static List<String> _parseImages(Map<String, dynamic> json) {
    if (json['image'] is List) {
      return List<String>.from(json['image'] as List);
    }
    if (json['images'] is List) {
      return (json['images'] as List)
          .map((e) {
            if (e is String) return e;
            if (e is Map) return e['url']?.toString() ?? '';
            return '';
          })
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return [];
  }

  static List<String> _parseAmenities(Map<String, dynamic> json) {
    final raw = json['amenities'];
    if (raw is! List) {
      return List<String>.from(raw ?? []);
    }

    return raw
        .map((item) {
          if (item is String) return item;
          if (item is Map) {
            return item['amenity']?['name']?.toString() ??
                item['name']?.toString() ??
                '';
          }
          return '';
        })
        .where((e) => e.isNotEmpty)
        .toList();
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    return int.tryParse(value.toString()) ?? 0;
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString());
  }

  void operator [](String other) {}
}
