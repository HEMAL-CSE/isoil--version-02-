// Update lib/services/notification_service.dart

import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class NotificationService {
  static final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  // Getter for FCM token
  static String? _fcmToken;
  static String? get fcmToken => _fcmToken;

  // List to store received notifications
  static List<Map<String, dynamic>> _notifications = [];

  static List<Map<String, dynamic>> get notifications => _notifications;

  static Future<void> initialize() async {
    print('🟡 Initializing Firebase Messaging...');

    // Initialize Firebase
    await Firebase.initializeApp();
    print('🟢 Firebase initialized');

    // Load saved notifications
    await _loadNotifications();

    // Request permission
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    print('🔔 Notification permission status: ${settings.authorizationStatus}');

    // Get device token
    await _getFCMToken();

    // Initialize local notifications
    const AndroidInitializationSettings androidInitializationSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosInitializationSettings =
    DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings =
    InitializationSettings(
      android: androidInitializationSettings,
      iOS: iosInitializationSettings,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        _onNotificationTap(response.payload);
      },
    );

    print('🟢 Local notifications initialized');

    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _addNotification(message);
      _showForegroundNotification(message);
    });

    // Handle when app is in background but opened
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _addNotification(message);
      _handleMessageOpened(message);
    });

    // Listen for token refresh
    _firebaseMessaging.onTokenRefresh.listen((newToken) {
      print('🔄 FCM Token refreshed: $newToken');
      _fcmToken = newToken;
      _saveTokenToServer(newToken);
    });
  }

  static void _addNotification(RemoteMessage message) {
    try {
      final notification = {
        'id': message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        'title': message.notification?.title ?? 'কৃষি অ্যাপ',
        'body': message.notification?.body ?? 'নতুন বার্তা',
        'data': message.data,
        'timestamp': DateTime.now().toIso8601String(),
        'read': false,
      };

      _notifications.insert(0, notification); // Add to beginning

      // Save to shared preferences
      saveNotifications();

      print('📨 Notification added: ${notification['title']}');
    } catch (e) {
      print('❌ Error adding notification: $e');
    }
  }

  static Future<void> _loadNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsJson = prefs.getString('notifications');

      if (notificationsJson != null) {
        final List<dynamic> notificationsList = json.decode(notificationsJson);
        _notifications = notificationsList.map((item) => Map<String, dynamic>.from(item)).toList();
        print('📂 Loaded ${_notifications.length} notifications from storage');
      }
    } catch (e) {
      print('❌ Error loading notifications: $e');
    }
  }

  static Future<void> saveNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsJson = json.encode(_notifications);
      await prefs.setString('notifications', notificationsJson);
    } catch (e) {
      print('❌ Error saving notifications: $e');
    }
  }

  static Future<void> _getFCMToken() async {
    try {
      String? token = await _firebaseMessaging.getToken();

      if (token != null) {
        _fcmToken = token;
        print('✅ FCM Token: $token');
        await _saveTokenToServer(token);
      } else {
        print('❌ Failed to get FCM token: Token is null');
      }
    } catch (e) {
      print('❌ Error getting FCM token: $e');
    }
  }

  static Future<void> _saveTokenToServer(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('user_id');

      if (userId != null) {
        print('✅ FCM token ready to be saved for user: $userId');
      }

      await prefs.setString('fcm_token', token);
      print('💾 FCM token saved locally');

    } catch (e) {
      print('❌ Error saving FCM token: $e');
    }
  }

  static Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
    await Firebase.initializeApp();
    _addNotification(message);
    _showNotification(message);
  }

  static Future<void> _showForegroundNotification(RemoteMessage message) async {
    _showNotification(message);
  }

  static Future<void> _showNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
    AndroidNotificationDetails(
      'agriculture_channel',
      'কৃষি সতর্কতা',
      channelDescription: 'কৃষি সম্পর্কিত গুরুত্বপূর্ণ সতর্কতা এবং আপডেট',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
      color: Color(0xFF4CAF50),
    );

    const DarwinNotificationDetails iosPlatformChannelSpecifics =
    DarwinNotificationDetails();

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iosPlatformChannelSpecifics,
    );

    await _flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      message.notification?.title ?? 'কৃষি অ্যাপ',
      message.notification?.body ?? 'নতুন নোটিফিকেশন',
      platformChannelSpecifics,
      payload: json.encode(message.data),
    );
  }

  static void _handleMessageOpened(RemoteMessage message) {
    print('👆 Notification tapped: ${message.messageId}');
    _onNotificationTap(json.encode(message.data));
  }

  static void _onNotificationTap(String? payload) {
    // Handle notification tap
    if (payload != null) {
      try {
        final data = json.decode(payload) as Map<String, dynamic>;
        final route = data['route'] ?? '/home';
        // You can use Navigator to navigate
        print('📍 Navigate to: $route');

        // Mark notification as read
        _markAsRead(payload);
      } catch (e) {
        print('❌ Error parsing notification payload: $e');
      }
    }
  }

  static void _markAsRead(String payload) {
    try {
      final data = json.decode(payload) as Map<String, dynamic>;
      final notificationId = data['notification_id'] ?? '';

      for (var i = 0; i < _notifications.length; i++) {
        final notifData = _notifications[i]['data'] as Map<String, dynamic>;
        if (notifData['notification_id'] == notificationId) {
          _notifications[i]['read'] = true;
          saveNotifications();
          break;
        }
      }
    } catch (e) {
      print('❌ Error marking notification as read: $e');
    }
  }

  static void markAllAsRead() {
    for (var notification in _notifications) {
      notification['read'] = true;
    }
    saveNotifications();
  }

  static void clearAllNotifications() {
    _notifications.clear();
    saveNotifications();
  }

  static int get unreadCount {
    return _notifications.where((n) => !(n['read'] as bool)).length;
  }
}