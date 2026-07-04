import 'package:flutter_application_kltn/features/notification/domain/entities/notification.dart';

class NotificationFactory {
  static NotificationEntity createBillNotification({
    required String userId,
    required String billId,
    required String roomNumber,
    required int totalAmount,
  }) {
    return NotificationEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      title: 'Hóa đơn điện nước mới',
      body: 'Phòng $roomNumber có hóa đơn mới: $totalAmountđ',
      type: 'BILL',
      relatedId: billId,
      isRead: false,
      createdAt: DateTime.now(),
      data: {'billId': billId, 'roomNumber': roomNumber, 'amount': totalAmount},
    );
  }

  static NotificationEntity createBookingCreatedNotification({
    required String userId,
    required String resourceId,
    required String resourceName,
    required String bookerName,
  }) {
    return NotificationEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      title: 'Đặt tài nguyên mới',
      body: '$bookerName đã đặt $resourceName',
      type: 'BOOKING',
      relatedId: resourceId,
      isRead: false,
      createdAt: DateTime.now(),
      data: {
        'resourceId': resourceId,
        'resourceName': resourceName,
        'bookerName': bookerName,
      },
    );
  }

  static NotificationEntity createBookingStartNotification({
    required String userId,
    required String resourceId,
    required String resourceName,
  }) {
    return NotificationEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      title: 'Bắt đầu sử dụng tài nguyên',
      body: 'Giờ bắt đầu sử dụng $resourceName',
      type: 'BOOKING_START',
      relatedId: resourceId,
      isRead: false,
      createdAt: DateTime.now(),
      data: {'resourceId': resourceId, 'resourceName': resourceName},
    );
  }

  static NotificationEntity createBookingEndNotification({
    required String userId,
    required String resourceId,
    required String resourceName,
  }) {
    return NotificationEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      title: 'Hết hạn sử dụng tài nguyên',
      body: 'Thời hạn sử dụng $resourceName đã kết thúc',
      type: 'BOOKING_END',
      relatedId: resourceId,
      isRead: false,
      createdAt: DateTime.now(),
      data: {'resourceId': resourceId, 'resourceName': resourceName},
    );
  }

  static NotificationEntity createBookingApprovedNotification({
    required String userId,
    required String bookingId,
    required String resourceId,
    required String resourceName,
    required String bookingTitle,
  }) {
    return NotificationEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      title: 'Yeu cau dat lich da duoc duyet',
      body: 'Dat lich "$bookingTitle" cho $resourceName da duoc host chap nhan',
      type: 'BOOKING_APPROVED',
      relatedId: bookingId,
      isRead: false,
      createdAt: DateTime.now(),
      data: {
        'bookingId': bookingId,
        'resourceId': resourceId,
        'resourceName': resourceName,
        'bookingTitle': bookingTitle,
      },
    );
  }

  static NotificationEntity createPaymentApprovedNotification({
    required String userId,
    required String billId,
    required String roomNumber,
  }) {
    return NotificationEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      title: 'Thanh toán được duyệt',
      body: 'Bằng chứng thanh toán của phòng $roomNumber được duyệt',
      type: 'PAYMENT',
      relatedId: billId,
      isRead: false,
      createdAt: DateTime.now(),
      data: {'billId': billId, 'roomNumber': roomNumber},
    );
  }

  static NotificationEntity createSystemNotification({
    required String userId,
    required String title,
    required String message,
    String? relatedId,
  }) {
    return NotificationEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      title: title,
      body: message,
      type: 'SYSTEM',
      relatedId: relatedId,
      isRead: false,
      createdAt: DateTime.now(),
    );
  }
}
