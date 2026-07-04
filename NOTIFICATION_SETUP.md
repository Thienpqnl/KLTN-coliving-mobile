# Push Notifications Implementation Guide

## Overview
Hệ thống push notifications hoàn chỉnh đã được thiết lập với các tính năng sau:
- Push notifications từ Firebase Cloud Messaging
- Local notifications khi app trong foreground
- Lưu trữ thông báo ở local
- UI screen hiển thị danh sách thông báo
- Badge icon trên home screen và dashboard

## Architecture

### Folder Structure
```
features/notification/
├── domain/
│   ├── entities/
│   │   └── notification.dart
│   ├── factories/
│   │   └── notification_factory.dart
│   ├── repositories/
│   │   └── notification_repository.dart
│   └── usecases/
│       └── notification_usecases.dart
├── data/
│   ├── datasources/
│   │   └── notification_local_datasource.dart
│   ├── models/
│   │   └── notification_model.dart
│   └── repositories/
│       └── notification_repository_impl.dart
└── presentation/
    ├── bloc/
    │   └── notification_bloc.dart
    └── screens/
        └── notification_screen.dart

core/services/
└── notification_service.dart
```

## Setup Instructions

### 1. Firebase Setup (Required)
```bash
# Install Firebase CLI
npm install -g firebase-tools

# Configure Firebase for your project
firebase login
firebase init
```

### 2. Android Configuration
Add to `android/app/build.gradle`:
```gradle
dependencies {
    implementation 'com.google.firebase:firebase-messaging:23.0.0'
}
```

### 3. iOS Configuration
Add to `ios/Podfile`:
```ruby
pod 'FirebaseMessaging'
```

### 4. Initialize Notification Service
In `main.dart`:
```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter_application_kltn/core/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Initialize Notification Service
  final notificationService = NotificationService();
  await notificationService.initialize();
  
  runApp(const MyApp());
}
```

### 5. Add to Navigation/Routing
```dart
// In your route configuration:
Navigator.pushNamed(
  context,
  '/notifications',
  arguments: {'userId': userId},
);

// Or in routes.dart:
'/notifications': (context) {
  final args = ModalRoute.of(context)?.settings.arguments as Map;
  return NotificationScreen(userId: args['userId']);
},
```

## Usage

### Creating Notifications

#### 1. When New Bill is Created
```dart
import 'package:flutter_application_kltn/features/notification/domain/factories/notification_factory.dart';
import 'package:flutter_application_kltn/features/notification/data/datasources/notification_local_datasource.dart';

final notification = NotificationFactory.createBillNotification(
  userId: userId,
  billId: billId,
  roomNumber: '101',
  totalAmount: 250000,
);

// Save to local storage
await localDataSource.saveNotification(notification);

// Emit to bloc to update UI
context.read<NotificationBloc>().add(
  NewNotificationReceived(notification),
);
```

#### 2. When User Books a Resource
```dart
final notification = NotificationFactory.createBookingCreatedNotification(
  userId: hostId, // Notify host
  resourceId: resourceId,
  resourceName: 'Phòng giặt',
  bookerName: 'Nguyễn Văn A',
);

await localDataSource.saveNotification(notification);

// Also notify other users
// Implement backend logic to send push notification via FCM
```

#### 3. When Booking Starts
```dart
final notification = NotificationFactory.createBookingStartNotification(
  userId: userId,
  resourceId: resourceId,
  resourceName: 'Phòng giặt',
);

await localDataSource.saveNotification(notification);
context.read<NotificationBloc>().add(NewNotificationReceived(notification));
```

#### 4. When Booking Ends
```dart
final notification = NotificationFactory.createBookingEndNotification(
  userId: userId,
  resourceId: resourceId,
  resourceName: 'Phòng giặt',
);

await localDataSource.saveNotification(notification);
context.read<NotificationBloc>().add(NewNotificationReceived(notification));
```

#### 5. Payment Approved
```dart
final notification = NotificationFactory.createPaymentApprovedNotification(
  userId: userId,
  billId: billId,
  roomNumber: '101',
);

await localDataSource.saveNotification(notification);
context.read<NotificationBloc>().add(NewNotificationReceived(notification));
```

### Displaying Notifications in UI

#### NotificationScreen
```dart
BlocProvider(
  create: (context) => getIt<NotificationBloc>()
    ..add(FetchNotifications(userId)),
  child: const NotificationScreen(userId: userId),
)
```

#### Notification Badge
The badge is automatically displayed on:
- Home Screen (Tenant)
- Host Dashboard

Based on `NotificationBloc` state with unread count.

## Notification Types

| Type | Usage | Example |
|------|-------|---------|
| `BILL` | Hóa đơn mới từ chủ nhà | "Hóa đơn điện nước mới - Phòng 101 có hóa đơn mới: 250,000đ" |
| `BOOKING` | Đặt tài nguyên mới | "Nguyễn Văn A đã đặt Phòng giặt" |
| `BOOKING_START` | Bắt đầu sử dụng tài nguyên | "Giờ bắt đầu sử dụng Phòng giặt" |
| `BOOKING_END` | Hết hạn sử dụng tài nguyên | "Thời hạn sử dụng Phòng giặt đã kết thúc" |
| `PAYMENT` | Thanh toán được duyệt | "Bằng chứng thanh toán của phòng 101 được duyệt" |
| `SYSTEM` | Thông báo hệ thống | Tuỳ chỉnh |

## Database Schema (Local Storage)

Notifications được lưu dưới dạng JSON trong `FlutterSecureStorage`:

```json
{
  "id": "1234567890",
  "userId": "user123",
  "title": "Hóa đơn điện nước mới",
  "body": "Phòng 101 có hóa đơn mới: 250,000đ",
  "type": "BILL",
  "relatedId": "bill123",
  "isRead": false,
  "createdAt": "2024-01-15T10:30:00.000Z",
  "data": {
    "billId": "bill123",
    "roomNumber": "101",
    "amount": 250000
  }
}
```

## Backend Integration (Firebase Cloud Messaging)

### Send Push Notification via FCM
```javascript
// Node.js example
const admin = require('firebase-admin');

admin.initializeApp();

const message = {
  notification: {
    title: 'Hóa đơn điện nước mới',
    body: 'Phòng 101 có hóa đơn mới: 250,000đ',
  },
  data: {
    billId: 'bill123',
    type: 'BILL',
  },
  topic: 'user_123', // Or send to specific device token
};

admin.messaging().send(message)
  .then((response) => {
    console.log('Message sent:', response);
  })
  .catch((error) => {
    console.log('Error sending message:', error);
  });
```

## Next Steps

1. **Firebase Setup**: Configure Firebase Console for your project
2. **Backend Integration**: Add FCM topic subscription when user logs in
3. **Scheduled Notifications**: For booking start/end notifications
4. **Deep Linking**: Navigate to specific screens when notification is tapped
5. **Sound & Vibration**: Customize notification settings per type
6. **Notification Channels**: Different channels for different notification types

## Testing

### Local Testing
```dart
// Create test notification
final testNotification = NotificationFactory.createBillNotification(
  userId: 'test_user',
  billId: 'bill_001',
  roomNumber: '101',
  totalAmount: 250000,
);

// Save to local storage
await localDataSource.saveNotification(testNotification);

// Emit to bloc
context.read<NotificationBloc>().add(
  NewNotificationReceived(testNotification),
);
```

### Firebase Testing
Use Firebase Console → Cloud Messaging to send test messages to your device.

## Common Issues

### 1. Notifications not showing
- Check Firebase initialization
- Verify notification permissions are granted
- Check Android channel configuration

### 2. Badge not updating
- Ensure NotificationBloc is properly initialized
- Check that NewNotificationReceived event is being emitted
- Verify userId matches

### 3. Local storage issues
- Clear app cache
- Check FlutterSecureStorage permissions
- Verify JSON serialization

## Support
Refer to Flutter Local Notifications and Firebase Messaging documentation for more details.
