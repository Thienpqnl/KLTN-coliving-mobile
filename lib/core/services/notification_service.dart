import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  late final Dio _dio;
  String? _currentUserId;

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: 'http://192.168.1.73:3000/api',
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _secureStorage.read(key: 'access_token');
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  Future<void> initialize() async {
    // Initialize Firebase Messaging
    await _initializeFirebaseMessaging();

    // Initialize local notifications
    await _initializeLocalNotifications();

    // Request notification permissions
    await _requestPermissions();

    // Set up message handlers
    _setupMessageHandlers();
    _listenForTokenRefresh();
  }

  Future<void> _initializeFirebaseMessaging() async {
    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _handleMessage(message);
    });

    // Handle background messages (when app is opened from notification)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleMessageOpenedApp(message);
    });
  }

  Future<void> _initializeLocalNotifications() async {
    const AndroidInitializationSettings androidInitSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosInitSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidInitSettings,
      iOS: iosInitSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
  }

  Future<void> getMyDeviceToken() async {
    // 1. Yêu cầu quyền thông báo (bắt buộc trên iOS và Android 13+)
    NotificationSettings settings = await FirebaseMessaging.instance
        .requestPermission(alert: true, badge: true, sound: true);

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      // 2. Lấy FCM Token của thiết bị
      String? token = await FirebaseMessaging.instance.getToken();

      // 3. In ra màn hình Console để copy
      print("================ FCM TOKEN ================");
      print(token);
      print("===========================================");
    } else {
      print("Người dùng từ chối cấp quyền thông báo");
    }
  }

  Future<void> _requestPermissions() async {
    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );
    print('User granted permission: ${settings.authorizationStatus}');
  }

  void _setupMessageHandlers() {
    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        _handleMessageOpenedApp(message);
      }
    });
  }

  void _listenForTokenRefresh() {
    FirebaseMessaging.instance.onTokenRefresh.listen((token) async {
      if (_currentUserId != null && _currentUserId!.isNotEmpty) {
        await registerDeviceToken(_currentUserId!, token: token);
      }
    });
  }

  void _handleMessage(RemoteMessage message) {
    print('Foreground message: ${message.notification?.title}');
    _showLocalNotification(
      id: message.hashCode,
      title: message.notification?.title ?? 'Notification',
      body: message.notification?.body ?? '',
      data: message.data,
    );
  }

  void _handleMessageOpenedApp(RemoteMessage message) {
    print('Message opened app: ${message.notification?.title}');
  }

  void _onNotificationTapped(NotificationResponse response) {
    print('Notification tapped: ${response.payload}');
  }

  Future<void> _showLocalNotification({
    required int id,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'default_channel',
          'Default Notifications',
          channelDescription: 'Notifications from app',
          importance: Importance.max,
          priority: Priority.high,
          showWhen: true,
        );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      id,
      title,
      body,
      notificationDetails,
      payload: data != null
          ? Uri(
              queryParameters: data.map((k, v) => MapEntry(k, v.toString())),
            ).query
          : null,
    );
  }

  Map<String, dynamic> buildDeviceTokenPayload({
    required String userId,
    required String token,
    String? deviceType,
    String? os,
  }) {
    return {
      'userId': userId,
      'token': token,
      'deviceType': deviceType ?? _getDeviceType(),
      'os': os ?? _getOsName(),
    };
  }

  Future<void> registerDeviceToken(
    String userId, {
    String? token,
    String? deviceType,
  }) async {
    _currentUserId = userId;

    final fcmToken = token ?? await getDeviceToken();
    if (fcmToken == null || fcmToken.isEmpty) {
      print('FCM token is empty, skipping backend sync');
      return;
    }

    final payload = buildDeviceTokenPayload(
      userId: userId,
      token: fcmToken,
      deviceType: deviceType,
    );

    try {
      await _dio.post('/device-tokens', data: payload);
      print('Device token synced to backend: $fcmToken');
    } catch (e) {
      print('Failed to sync device token to backend: $e');
    }
  }

  Future<void> removeDeviceToken(String userId, {String? token}) async {
    final fcmToken = token ?? await getDeviceToken();
    if (fcmToken == null || fcmToken.isEmpty) {
      return;
    }

    try {
      await _dio.delete(
        '/device-tokens',
        data: {'userId': userId, 'token': fcmToken},
      );
      print('Device token removed from backend');
    } catch (e) {
      print('Failed to remove device token from backend: $e');
    }
  }

  Future<String?> getDeviceToken() async {
    return await FirebaseMessaging.instance.getToken();
  }

  Future<void> subscribeToTopic(String topic) async {
    await FirebaseMessaging.instance.subscribeToTopic(topic);
    print('Subscribed to topic: $topic');
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    await FirebaseMessaging.instance.unsubscribeFromTopic(topic);
    print('Unsubscribed from topic: $topic');
  }

  String _getDeviceType() {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'ANDROID';
      case TargetPlatform.iOS:
        return 'IOS';
      default:
        return 'OTHER';
    }
  }

  String _getOsName() {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'android';
      case TargetPlatform.iOS:
        return 'ios';
      default:
        return 'other';
    }
  }
}
