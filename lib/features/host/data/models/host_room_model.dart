// features/host/data/models/host_room_model.dart
import '../../domain/entities/host_room_entity.dart';

class HostRoomModel extends HostRoomEntity {
  const HostRoomModel({
    required super.id,
    required super.title,
    required super.description,
    required super.address,
    required super.price,
    required super.priceText,
    required super.images,
  });

  // Map từ JSON trả về của /api/rooms-upload [cite: 16, 17, 25]
  factory HostRoomModel.fromJson(Map<String, dynamic> json) {
    // Xử lý bóc tách mảng ảnh từ cấu trúc JSON [{ "url": "..." }] [cite: 17]
    List<String> parsedImages = [];
    if (json['images'] != null) {
      parsedImages = (json['images'] as List)
          .map((img) => img['url'] as String? ?? '')
          .where((url) => url.isNotEmpty)
          .toList();
    } else if (json['image'] != null) {
      parsedImages = List<String>.from(json['image']);
    }

    return HostRoomModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      address: json['address'] as String? ?? '',
      price: (json['price'] as num? ?? 0).toDouble(),
      priceText: json['priceText'] as String? ?? '${json['price']} đ/tháng',
      images: parsedImages,
    );
  }

  // Chuyển đổi ngược sang JSON khi tạo phòng mới (POST /api/rooms-upload/create)
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'price': price,
      'address': address,
      'image': images, // Gửi mảng link ảnh lên API
    };
  }
}
