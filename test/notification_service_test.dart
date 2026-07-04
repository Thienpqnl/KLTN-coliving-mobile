import 'package:flutter_application_kltn/core/services/notification_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NotificationService device token payload', () {
    test('builds payload with user id, token and device metadata', () {
      final service = NotificationService();
      final payload = service.buildDeviceTokenPayload(
        userId: 'user-123',
        token: 'token-abc',
        deviceType: 'ANDROID',
      );

      expect(payload['userId'], 'user-123');
      expect(payload['token'], 'token-abc');
      expect(payload['deviceType'], 'ANDROID');
      expect(payload['os'], 'android');
    });
  });
}
