import 'dart:convert';
import 'package:flutter_application_kltn/features/notification/data/models/notification_model.dart';
import 'package:flutter_application_kltn/features/notification/domain/entities/notification.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class NotificationLocalDataSource {
  Future<List<NotificationEntity>> getNotifications(String userId);
  Future<List<NotificationEntity>> getUnreadNotifications(String userId);
  Future<void> markAsRead(String notificationId);
  Future<void> markAllAsRead(String userId);
  Future<void> deleteNotification(String notificationId);
  Future<void> deleteAllNotifications(String userId);
  Future<int> getUnreadCount(String userId);
  Future<void> saveNotification(NotificationEntity notification);
}

class NotificationLocalDataSourceImpl implements NotificationLocalDataSource {
  final FlutterSecureStorage secureStorage;

  NotificationLocalDataSourceImpl({required this.secureStorage});

  static const String _notificationsKey = 'notifications';

  @override
  Future<List<NotificationEntity>> getNotifications(String userId) async {
    try {
      final jsonString = await secureStorage.read(
        key: '$_notificationsKey:$userId',
      );

      if (jsonString == null) {
        return [];
      }

      final jsonList = json.decode(jsonString) as List;
      final notifications = jsonList
          .map(
            (item) => NotificationModel.fromJson(
              item as Map<String, dynamic>,
            ).toEntity(),
          )
          .toList();

      // Sort by createdAt descending
      notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return notifications;
    } catch (e) {
      throw Exception('Failed to get notifications: $e');
    }
  }

  @override
  Future<List<NotificationEntity>> getUnreadNotifications(String userId) async {
    try {
      final notifications = await getNotifications(userId);
      return notifications.where((n) => !n.isRead).toList();
    } catch (e) {
      throw Exception('Failed to get unread notifications: $e');
    }
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    try {
      final all = await secureStorage.readAll();
      for (final entry in all.entries) {
        if (!entry.key.startsWith('$_notificationsKey:') ||
            entry.value.isEmpty) {
          continue;
        }

        final jsonList = json.decode(entry.value) as List;
        var changed = false;
        final updated = jsonList.map((item) {
          final model = NotificationModel.fromJson(
            item as Map<String, dynamic>,
          );
          if (model.id == notificationId && !model.isRead) {
            changed = true;
            return NotificationModel.fromEntity(
              model.toEntity().copyWith(isRead: true),
            ).toJson();
          }
          return model.toJson();
        }).toList();

        if (changed) {
          await secureStorage.write(
            key: entry.key,
            value: json.encode(updated),
          );
          break;
        }
      }
    } catch (e) {
      throw Exception('Failed to mark as read: $e');
    }
  }

  @override
  Future<void> markAllAsRead(String userId) async {
    try {
      final jsonString = await secureStorage.read(
        key: '$_notificationsKey:$userId',
      );

      if (jsonString == null) return;

      final jsonList = json.decode(jsonString) as List;
      final notifications = jsonList.map((item) {
        final model = NotificationModel.fromJson(item as Map<String, dynamic>);
        final entity = model.toEntity().copyWith(isRead: true);
        return NotificationModel.fromEntity(entity);
      }).toList();

      final updatedJson = json.encode(
        notifications.map((n) => n.toJson()).toList(),
      );

      await secureStorage.write(
        key: '$_notificationsKey:$userId',
        value: updatedJson,
      );
    } catch (e) {
      throw Exception('Failed to mark all as read: $e');
    }
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    try {
      final all = await secureStorage.readAll();
      for (final entry in all.entries) {
        if (!entry.key.startsWith('$_notificationsKey:') ||
            entry.value.isEmpty) {
          continue;
        }

        final jsonList = json.decode(entry.value) as List;
        final before = jsonList.length;
        final updated = jsonList.where((item) {
          final model = NotificationModel.fromJson(
            item as Map<String, dynamic>,
          );
          return model.id != notificationId;
        }).toList();

        if (updated.length != before) {
          await secureStorage.write(
            key: entry.key,
            value: json.encode(updated),
          );
          break;
        }
      }
    } catch (e) {
      throw Exception('Failed to delete notification: $e');
    }
  }

  @override
  Future<void> deleteAllNotifications(String userId) async {
    try {
      await secureStorage.delete(key: '$_notificationsKey:$userId');
    } catch (e) {
      throw Exception('Failed to delete all notifications: $e');
    }
  }

  @override
  Future<int> getUnreadCount(String userId) async {
    try {
      final notifications = await getUnreadNotifications(userId);
      return notifications.length;
    } catch (e) {
      throw Exception('Failed to get unread count: $e');
    }
  }

  @override
  Future<void> saveNotification(NotificationEntity notification) async {
    try {
      final notifications = await getNotifications(notification.userId);
      final updatedNotifications = [notification, ...notifications];

      final jsonString = json.encode(
        updatedNotifications
            .map((n) => NotificationModel.fromEntity(n).toJson())
            .toList(),
      );

      await secureStorage.write(
        key: '$_notificationsKey:${notification.userId}',
        value: jsonString,
      );
    } catch (e) {
      throw Exception('Failed to save notification: $e');
    }
  }
}
