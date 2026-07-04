import 'package:flutter_application_kltn/features/notification/domain/entities/notification.dart';
import 'package:flutter_application_kltn/features/notification/domain/factories/notification_factory.dart';
import 'package:flutter_application_kltn/features/notification/data/datasources/notification_local_datasource.dart';
import 'package:flutter_application_kltn/features/notification/presentation/bloc/notification_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

/// Helper class to manage notifications in the app
class NotificationHelper {
  /// Save notification locally and update UI
  static Future<void> createAndShowNotification(
    BuildContext context, {
    required NotificationEntity notification,
    required NotificationLocalDataSource localDataSource,
  }) async {
    try {
      // Save to local storage
      await localDataSource.saveNotification(notification);

      // Update UI through bloc
      if (context.mounted) {
        context.read<NotificationBloc>().add(
          NewNotificationReceived(notification),
        );
      }
    } catch (e) {
      print('Error creating notification: $e');
    }
  }

  /// Create bill notification
  static Future<void> notifyNewBill(
    BuildContext context, {
    required NotificationLocalDataSource localDataSource,
    required String userId,
    required String billId,
    required String roomNumber,
    required int totalAmount,
  }) async {
    final notification = NotificationFactory.createBillNotification(
      userId: userId,
      billId: billId,
      roomNumber: roomNumber,
      totalAmount: totalAmount,
    );

    await createAndShowNotification(
      context,
      notification: notification,
      localDataSource: localDataSource,
    );
  }

  /// Notify about new booking
  static Future<void> notifyNewBooking(
    BuildContext context, {
    required NotificationLocalDataSource localDataSource,
    required String userId,
    required String resourceId,
    required String resourceName,
    required String bookerName,
  }) async {
    final notification = NotificationFactory.createBookingCreatedNotification(
      userId: userId,
      resourceId: resourceId,
      resourceName: resourceName,
      bookerName: bookerName,
    );

    await createAndShowNotification(
      context,
      notification: notification,
      localDataSource: localDataSource,
    );
  }

  /// Notify about booking start
  static Future<void> notifyBookingStart(
    BuildContext context, {
    required NotificationLocalDataSource localDataSource,
    required String userId,
    required String resourceId,
    required String resourceName,
  }) async {
    final notification = NotificationFactory.createBookingStartNotification(
      userId: userId,
      resourceId: resourceId,
      resourceName: resourceName,
    );

    await createAndShowNotification(
      context,
      notification: notification,
      localDataSource: localDataSource,
    );
  }

  /// Notify about booking end
  static Future<void> notifyBookingEnd(
    BuildContext context, {
    required NotificationLocalDataSource localDataSource,
    required String userId,
    required String resourceId,
    required String resourceName,
  }) async {
    final notification = NotificationFactory.createBookingEndNotification(
      userId: userId,
      resourceId: resourceId,
      resourceName: resourceName,
    );

    await createAndShowNotification(
      context,
      notification: notification,
      localDataSource: localDataSource,
    );
  }

  /// Notify about payment approval
  static Future<void> notifyPaymentApproved(
    BuildContext context, {
    required NotificationLocalDataSource localDataSource,
    required String userId,
    required String billId,
    required String roomNumber,
  }) async {
    final notification = NotificationFactory.createPaymentApprovedNotification(
      userId: userId,
      billId: billId,
      roomNumber: roomNumber,
    );

    await createAndShowNotification(
      context,
      notification: notification,
      localDataSource: localDataSource,
    );
  }

  /// Create custom system notification
  static Future<void> notifySystem(
    BuildContext context, {
    required NotificationLocalDataSource localDataSource,
    required String userId,
    required String title,
    required String message,
    String? relatedId,
  }) async {
    final notification = NotificationFactory.createSystemNotification(
      userId: userId,
      title: title,
      message: message,
      relatedId: relatedId,
    );

    await createAndShowNotification(
      context,
      notification: notification,
      localDataSource: localDataSource,
    );
  }
}
