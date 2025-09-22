import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// It only prints in debug mode due to the kDebugMode check, ensuring clean release builds.
class AppLogger {
  static void log(dynamic message) {
    if (kDebugMode) {
      print('log: $message');
    }
  }
}

class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  // Topic
  static const String topicAllUsers = 'all_users';
  static const String topicUpdates = 'updates';

  // Initialize notification services
  static Future<void> initialize() async {
    // Request notification permissions
    await requestNotificationPermission();

    // Set up foreground notification presentation options
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // Initialize local notifications for foreground messages
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@drawable/ic_notification');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
        );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle notification tap
        AppLogger.log('Notification tapped: ${response.payload}');
        // You can add navigation logic here if needed
      },
    );

    // Set up foreground message handler
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Listen for token refresh
    _messaging.onTokenRefresh.listen((newToken) {
      AppLogger.log('New FCM Token: $newToken');
      // Send this new token to your backend server
    });
  }

  /// Request notification permissions
  static Future<void> requestNotificationPermission() async {
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    AppLogger.log('User granted permission: ${settings.authorizationStatus}');
  }

  /// Get FCM token for the current device
  static Future<String?> getFCMToken() async {
    String? token = await _messaging.getToken();
    AppLogger.log('FCM Token: $token');
    // Send this token to your backend server to send targeted notifications
    return token;
  }

  /// Handle foreground messages by showing a local notification
  static Future<void> _handleForegroundMessage(RemoteMessage message) async {
    AppLogger.log('Got a message whilst in the foreground!');
    AppLogger.log('Message data: ${message.data}');

    // Show notification if it contains a notification payload
    if (message.notification != null) {
      AppLogger.log(
        'Message also contained a notification: ${message.notification}',
      );

      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            'high_importance_channel',
            'High Importance Notifications',
            importance: Importance.max,
            priority: Priority.high,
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
        message.hashCode,
        message.notification?.title,
        message.notification?.body,
        notificationDetails,
        payload: message.data.toString(),
      );
    }
  }

  /// Subscribe to default topics that all users should receive
  static Future<void> subscribeToDefaultTopics() async {
    try {
      // Subscribe to general topics
      await _messaging.subscribeToTopic(topicAllUsers);
      await _messaging.subscribeToTopic(topicUpdates);

      AppLogger.log('Subscribed to default topics');
    } catch (e) {
      AppLogger.log('Error subscribing to default topics: $e');
    }
  }

  /// Shows a local notification for testing purposes.
  static Future<void> showTestNotification() async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'test_channel', // A unique channel ID for test notifications
          'Test Notifications',
          channelDescription:
              'This channel is used for testing local notifications.',
          importance: Importance.max,
          priority: Priority.high,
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
      0,
      'KMRL DocHub',
      'You received a new document.',
      notificationDetails,
    );
    AppLogger.log('Showing a test notification.');
  }

  /// Shows a local notification when a new document is received.
  static Future<void> showNewDocumentNotification(String documentName) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'new_document_channel', // A unique channel ID for new documents
          'New Documents',
          channelDescription:
              'This channel is used for notifying about new documents.',
          importance: Importance.max,
          priority: Priority.high,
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
      1,
      'New Document Received',
      documentName,
      notificationDetails,
    );
    AppLogger.log('Showing a new document notification for: $documentName');
  }

  /// Shows a local notification when a new document is received.
  
}
