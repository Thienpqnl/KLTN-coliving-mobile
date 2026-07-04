import 'package:flutter_application_kltn/features/notification/domain/entities/notification.dart';
import 'package:flutter_application_kltn/features/notification/domain/repositories/notification_repository.dart';

class GetNotifications {
  final NotificationRepository repository;

  GetNotifications(this.repository);

  Future<List<NotificationEntity>> call(String userId) {
    return repository.getNotifications(userId);
  }
}

class GetUnreadNotifications {
  final NotificationRepository repository;

  GetUnreadNotifications(this.repository);

  Future<List<NotificationEntity>> call(String userId) {
    return repository.getUnreadNotifications(userId);
  }
}

class GetUnreadCount {
  final NotificationRepository repository;

  GetUnreadCount(this.repository);

  Future<int> call(String userId) {
    return repository.getUnreadCount(userId);
  }
}

class MarkAsRead {
  final NotificationRepository repository;

  MarkAsRead(this.repository);

  Future<void> call(String notificationId) {
    return repository.markAsRead(notificationId);
  }
}

class MarkAllAsRead {
  final NotificationRepository repository;

  MarkAllAsRead(this.repository);

  Future<void> call(String userId) {
    return repository.markAllAsRead(userId);
  }
}

class DeleteNotification {
  final NotificationRepository repository;

  DeleteNotification(this.repository);

  Future<void> call(String notificationId) {
    return repository.deleteNotification(notificationId);
  }
}

class DeleteAllNotifications {
  final NotificationRepository repository;

  DeleteAllNotifications(this.repository);

  Future<void> call(String userId) {
    return repository.deleteAllNotifications(userId);
  }
}
