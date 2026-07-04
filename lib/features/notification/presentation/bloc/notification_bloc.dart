import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_application_kltn/features/notification/domain/entities/notification.dart';
import 'package:flutter_application_kltn/features/notification/domain/usecases/notification_usecases.dart';

// Events
abstract class NotificationEvent {}

class FetchNotifications extends NotificationEvent {
  final String userId;
  FetchNotifications(this.userId);
}

class RefreshNotifications extends NotificationEvent {
  final String userId;
  RefreshNotifications(this.userId);
}

class MarkAsReadEvent extends NotificationEvent {
  final String notificationId;
  MarkAsReadEvent(this.notificationId);
}

class MarkAllAsReadEvent extends NotificationEvent {
  final String userId;
  MarkAllAsReadEvent(this.userId);
}

class DeleteNotificationEvent extends NotificationEvent {
  final String notificationId;
  DeleteNotificationEvent(this.notificationId);
}

class DeleteAllNotificationsEvent extends NotificationEvent {
  final String userId;
  DeleteAllNotificationsEvent(this.userId);
}

class NewNotificationReceived extends NotificationEvent {
  final NotificationEntity notification;
  NewNotificationReceived(this.notification);
}

// States
abstract class NotificationState {}

class NotificationInitial extends NotificationState {}

class NotificationLoading extends NotificationState {}

class NotificationLoaded extends NotificationState {
  final List<NotificationEntity> notifications;
  final int unreadCount;

  NotificationLoaded({required this.notifications, required this.unreadCount});
}

class NotificationFailure extends NotificationState {
  final String error;
  NotificationFailure(this.error);
}

// Bloc
class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final GetNotifications getNotifications;
  final GetUnreadNotifications getUnreadNotifications;
  final GetUnreadCount getUnreadCount;
  final MarkAsRead markAsRead;
  final MarkAllAsRead markAllAsRead;
  final DeleteNotification deleteNotification;
  final DeleteAllNotifications deleteAllNotifications;

  NotificationBloc({
    required this.getNotifications,
    required this.getUnreadNotifications,
    required this.getUnreadCount,
    required this.markAsRead,
    required this.markAllAsRead,
    required this.deleteNotification,
    required this.deleteAllNotifications,
  }) : super(NotificationInitial()) {
    on<FetchNotifications>(_onFetchNotifications);
    on<RefreshNotifications>(_onRefreshNotifications);
    on<MarkAsReadEvent>(_onMarkAsRead);
    on<MarkAllAsReadEvent>(_onMarkAllAsRead);
    on<DeleteNotificationEvent>(_onDeleteNotification);
    on<DeleteAllNotificationsEvent>(_onDeleteAllNotifications);
    on<NewNotificationReceived>(_onNewNotificationReceived);
  }

  Future<void> _onFetchNotifications(
    FetchNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    emit(NotificationLoading());
    try {
      final notifications = await getNotifications(event.userId);
      final unreadCount = await getUnreadCount(event.userId);

      emit(
        NotificationLoaded(
          notifications: notifications,
          unreadCount: unreadCount,
        ),
      );
    } catch (e) {
      emit(NotificationFailure('Failed to fetch notifications: $e'));
    }
  }

  Future<void> _onRefreshNotifications(
    RefreshNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      final notifications = await getNotifications(event.userId);
      final unreadCount = await getUnreadCount(event.userId);

      emit(
        NotificationLoaded(
          notifications: notifications,
          unreadCount: unreadCount,
        ),
      );
    } catch (e) {
      emit(NotificationFailure('Failed to refresh notifications: $e'));
    }
  }

  Future<void> _onMarkAsRead(
    MarkAsReadEvent event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      await markAsRead(event.notificationId);

      if (state is NotificationLoaded) {
        final currentState = state as NotificationLoaded;
        final updatedNotifications = currentState.notifications
            .map(
              (n) =>
                  n.id == event.notificationId ? n.copyWith(isRead: true) : n,
            )
            .toList();

        emit(
          NotificationLoaded(
            notifications: updatedNotifications,
            unreadCount: currentState.unreadCount - 1,
          ),
        );
      }
    } catch (e) {
      emit(NotificationFailure('Failed to mark as read: $e'));
    }
  }

  Future<void> _onMarkAllAsRead(
    MarkAllAsReadEvent event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      await markAllAsRead(event.userId);

      if (state is NotificationLoaded) {
        final currentState = state as NotificationLoaded;
        final updatedNotifications = currentState.notifications
            .map((n) => n.copyWith(isRead: true))
            .toList();

        emit(
          NotificationLoaded(
            notifications: updatedNotifications,
            unreadCount: 0,
          ),
        );
      }
    } catch (e) {
      emit(NotificationFailure('Failed to mark all as read: $e'));
    }
  }

  Future<void> _onDeleteNotification(
    DeleteNotificationEvent event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      await deleteNotification(event.notificationId);

      if (state is NotificationLoaded) {
        final currentState = state as NotificationLoaded;
        final updatedNotifications = currentState.notifications
            .where((n) => n.id != event.notificationId)
            .toList();

        emit(
          NotificationLoaded(
            notifications: updatedNotifications,
            unreadCount: currentState.unreadCount,
          ),
        );
      }
    } catch (e) {
      emit(NotificationFailure('Failed to delete notification: $e'));
    }
  }

  Future<void> _onDeleteAllNotifications(
    DeleteAllNotificationsEvent event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      await deleteAllNotifications(event.userId);
      emit(NotificationLoaded(notifications: [], unreadCount: 0));
    } catch (e) {
      emit(NotificationFailure('Failed to delete all notifications: $e'));
    }
  }

  Future<void> _onNewNotificationReceived(
    NewNotificationReceived event,
    Emitter<NotificationState> emit,
  ) async {
    if (state is NotificationLoaded) {
      final currentState = state as NotificationLoaded;
      final updatedNotifications = [
        event.notification,
        ...currentState.notifications,
      ];

      emit(
        NotificationLoaded(
          notifications: updatedNotifications,
          unreadCount: currentState.unreadCount + 1,
        ),
      );
    }
  }
}
