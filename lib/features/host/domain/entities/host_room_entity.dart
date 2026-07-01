class HostRoomEntity {
  final String id;
  final String title;
  final String description;
  final String address;
  final double price;
  final String priceText;
  final List<String> images;

  const HostRoomEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.address,
    required this.price,
    required this.priceText,
    required this.images,
  });
}
