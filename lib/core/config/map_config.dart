/// Cấu hình Google Maps.
///
/// Thay [googleMapsApiKey] bằng API key của bạn (cùng key với web NEXT_PUBLIC_GOOGLE_MAPS_API_KEY),
/// hoặc chạy app với:
/// flutter run --dart-define=GOOGLE_MAPS_API_KEY=your_key_here
class MapConfig {
  static const String googleMapsApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
    defaultValue: 'AIzaSyA-2ZnMwxfDi2EN6JZoewxPrrzGQDUiacQ',
  );

  static const double defaultLat = 10.762622;
  static const double defaultLng = 106.660172;
  static const double defaultZoom = 14.0;
}
