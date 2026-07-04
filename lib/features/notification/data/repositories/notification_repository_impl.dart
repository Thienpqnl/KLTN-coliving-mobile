import 'package:flutter_application_kltn/features/notification/data/datasources/notification_local_datasource.dart';
import 'package:flutter_application_kltn/features/notification/domain/entities/notification.dart';
import 'package:flutter_application_kltn/features/notification/domain/repositories/notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationLocalDataSource localDataSource;

  NotificationRepositoryImpl({required this.localDataSource});

  @override
  Future<List<NotificationEntity>> getNotifications(String userId) async {
    try {
      final notifications = await localDataSource.getNotifications(userId);
      return notifications;
    } on Exception catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<List<NotificationEntity>> getUnreadNotifications(String userId) async {
    try {
      final notifications = await localDataSource.getUnreadNotifications(
        userId,
      );
      return notifications;
    } on Exception catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    try {
      await localDataSource.markAsRead(notificationId);
    } on Exception catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<void> markAllAsRead(String userId) async {
    try {
      await localDataSource.markAllAsRead(userId);
    } on Exception catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    try {
      await localDataSource.deleteNotification(notificationId);
    } on Exception catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<void> deleteAllNotifications(String userId) async {
    try {
      await localDataSource.deleteAllNotifications(userId);
    } on Exception catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<int> getUnreadCount(String userId) async {
    try {
      final count = await localDataSource.getUnreadCount(userId);
      return count;
    } on Exception catch (e) {
      throw Exception(e.toString());
    }
  }
}
