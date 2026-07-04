/// Integration Examples for Push Notifications

/// 1. EXAMPLE: Creating notification when shared resource is booked
/// 
/// Location: shared_resource_bloc.dart
/// Event: CreateBooking
/// 
/// ```dart
/// on<CreateBooking>((event, emit) async {
///   try {
///     emit(SharedResourceLoading());
///     
///     // Create booking (existing code)
///     await createBooking(event.resourceId, ...);
///     
///     // NEW: Create notifications
///     final notification = NotificationFactory.createBookingCreatedNotification(
///       userId: hostUserId, // Notify host
///       resourceId: event.resourceId,
///       resourceName: resource.name,
///       bookerName: currentUserName,
///     );
///     
///     // Save notification locally
///     await localDataSource.saveNotification(notification);
///     
///     // Update bloc state
///     notificationBloc.add(NewNotificationReceived(notification));
///     
///     emit(BookingCreated(message: 'Đặt lịch thành công'));
///   } catch (e) {
///     emit(SharedResourceFailure(error: e.toString()));
///   }
/// });
/// ```

/// 2. EXAMPLE: Creating notification when new bill is created
/// 
/// Location: utility_bill_bloc.dart
/// Event: FetchUtilityBills or create bill endpoint
/// 
/// ```dart
/// // In repository when creating bill
/// final notification = NotificationFactory.createBillNotification(
///   userId: tenantUserId,
///   billId: bill.id,
///   roomNumber: bill.roomNumber,
///   totalAmount: bill.totalAmount,
/// );
/// 
/// await notificationLocalDataSource.saveNotification(notification);
/// 
/// // Emit to tenant's notification bloc
/// // Send via FCM to notify in real-time if needed
/// ```

/// 3. EXAMPLE: Creating notification when payment is approved
/// 
/// Location: utility_bill_bloc.dart
/// Event: ApprovePaymentProof
/// 
/// ```dart
/// on<ApprovePaymentProof>((event, emit) async {
///   try {
///     // Approve payment (existing code)
///     await approvePayment(event.billId);
///     
///     // NEW: Notify tenant
///     final notification = NotificationFactory.createPaymentApprovedNotification(
///       userId: tenantUserId,
///       billId: event.billId,
///       roomNumber: bill.roomNumber,
///     );
///     
///     await localDataSource.saveNotification(notification);
///     tenantNotificationBloc.add(NewNotificationReceived(notification));
///     
///     emit(PaymentProofApproved(message: 'Thanh toán được duyệt'));
///   } catch (e) {
///     emit(UtilityBillFailure(error: e.toString()));
///   }
/// });
/// ```

/// 4. EXAMPLE: Broadcast notifications to multiple users
/// 
/// When a resource booking is created, notify:
/// - The host (resource owner)
/// - Other users with similar interests (optional)
/// 
/// ```dart
/// // Create booking event
/// final hosting = await getHostingByResourceId(resourceId);
/// final host = hosting.user;
/// 
/// // Notify host
/// final hostNotification = NotificationFactory.createBookingCreatedNotification(
///   userId: host.id,
///   resourceId: resourceId,
///   resourceName: resource.name,
///   bookerName: currentUser.name,
/// );
/// 
/// await notificationLocalDataSource.saveNotification(hostNotification);
/// await sendFCMNotification(host.deviceToken, hostNotification);
///
/// // Also notify other residents in same room (if applicable)
/// final roomMates = await getRoomMates(currentUser.roomId);
/// for (var roommate in roomMates) {
///   final roommateNotification = NotificationFactory.createSystemNotification(
///     userId: roommate.id,
///     title: '${currentUser.name} đã đặt ${resource.name}',
///     message: 'Thời gian: từ ${startTime} đến ${endTime}',
///     relatedId: resourceId,
///   );
///   
///   await notificationLocalDataSource.saveNotification(roommateNotification);
///   await sendFCMNotification(roommate.deviceToken, roommateNotification);
/// }
/// ```

/// 5. EXAMPLE: Scheduled notifications for booking reminders
/// 
/// Location: Background service or scheduled task
/// 
/// ```dart
/// // Check all approved bookings and notify when time is close
/// Future<void> checkBookingReminders() async {
///   final approvedBookings = await getApprovedBookings();
///   
///   for (var booking in approvedBookings) {
///     final timeUntilStart = booking.startTime.difference(DateTime.now());
///     
///     // Notify 1 hour before
///     if (timeUntilStart.inMinutes <= 60 && timeUntilStart.inMinutes > 59) {
///       final notification = NotificationFactory.createBookingStartNotification(
///         userId: booking.userId,
///         resourceId: booking.resourceId,
///         resourceName: booking.resource.name,
///       );
///       
///       await localDataSource.saveNotification(notification);
///       // Show local notification
///     }
///   }
/// }
/// ```

/// 6. EXAMPLE: Complete integration in UI (SharedResourcesScreen)
/// 
/// ```dart
/// class SharedResourcesScreen extends StatefulWidget {
///   // ... existing code
///   
///   @override
///   void initState() {
///     super.initState();
///     // Fetch resources
///     context.read<SharedResourceBloc>().add(FetchSharedResources(widget.roomId));
///     
///     // Fetch and display notifications
///     context.read<NotificationBloc>().add(FetchNotifications(userId));
///   }
///   
///   void _showBookingDialog(SharedResourceEntity resource) {
///     // ... existing booking dialog code
///     
///     ElevatedButton(
///       onPressed: () {
///         // Create booking
///         context.read<SharedResourceBloc>().add(
///           CreateBooking(
///             resourceId: resource.id,
///             title: titleController.text,
///             startTime: startTime!,
///             endTime: endTime!,
///           ),
///         );
///         
///         // Show confirmation with notification
///         // Notification will be auto-created by bloc
///         Navigator.pop(context);
///       },
///       child: const Text('Đặt lịch'),
///     ),
///   }
/// }
/// ```

/// 7. EXAMPLE: FCM Topic Subscription on Login
/// 
/// Location: auth_bloc.dart or after login
/// 
/// ```dart
/// Future<void> setupNotificationSubscriptions(String userId) async {
///   final notificationService = NotificationService();
///   
///   // Subscribe to user-specific topic
///   await notificationService.subscribeToTopic('user_$userId');
///   
///   // Subscribe to room topic for shared notifications
///   final room = await getUserRoom(userId);
///   await notificationService.subscribeToTopic('room_${room.id}');
///   
///   // Get and save device token for push notifications
///   final deviceToken = await notificationService.getDeviceToken();
///   await updateUserDeviceToken(userId, deviceToken);
/// }
/// ```

/// 8. EXAMPLE: Clear old notifications (housekeeping)
/// 
/// ```dart
/// Future<void> clearOldNotifications(String userId) async {
///   final notifications = await getNotifications(userId);
///   final oneWeekAgo = DateTime.now().subtract(Duration(days: 7));
///   
///   for (var notification in notifications) {
///     if (notification.createdAt.isBefore(oneWeekAgo)) {
///       await deleteNotification(notification.id);
///     }
///   }
/// }
/// ```

// This file serves as documentation for integrating notifications throughout the app.
// Copy the relevant code examples into your feature blocs and services.
