import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart';
import '../api/device_token_api.dart';
import '../models/notification_model.dart';

class NotificationService {
  // ─── Singleton ─────────────────────────────────────────────────────────────
  static final NotificationService instance = NotificationService._();
  NotificationService._();

  final _messaging   = FirebaseMessaging.instance;
  final _localNotif  = FlutterLocalNotificationsPlugin();

  // Stream phát sự kiện notification mới → UI lắng nghe để cập nhật badge/list
  final StreamController<AppNotification> onNewNotification =
      StreamController<AppNotification>.broadcast();

  // Danh sách notification trong phiên (demo — thực tế lưu DB local)
  final List<AppNotification> notifications = [];

  // ─── INIT ──────────────────────────────────────────────────────────────────
  Future<void> init() async {
    // 1. Xin quyền
    final settings = await _messaging.requestPermission(
      alert: true, badge: true, sound: true,
    );
    debugPrint('[FCM] Permission: ${settings.authorizationStatus}');

    // 2. Setup local notification channel (Android)
    await _setupLocalNotifications();

    // 3. Lấy và gửi token lên backend
    await _registerToken();

    // 4. Lắng nghe token refresh
    _messaging.onTokenRefresh.listen(_onTokenRefresh);

    // 5. Xử lý 3 trạng thái
    _handleForeground();
    _handleBackgroundTap();
    await _handleTerminatedTap();
  }

  // ─── Setup Android Notification Channel ───────────────────────────────────
  Future<void> _setupLocalNotifications() async {
    const channel = AndroidNotificationChannel(
      'high_importance_channel',
      'Thông báo quan trọng',
      description: 'Kênh nhận thông báo từ hệ thống',
      importance: Importance.high,
      playSound: true,
    );

    await _localNotif
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    await _localNotif.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        ),
      ),
      onDidReceiveNotificationResponse: (details) {
        // User tap notification khi app foreground
        if (details.payload != null) {
          final data = jsonDecode(details.payload!) as Map<String, dynamic>;
          _navigate(data);
        }
      },
    );
  }

  // ─── Foreground: App đang mở ───────────────────────────────────────────────
  void _handleForeground() {
    FirebaseMessaging.onMessage.listen((message) {
      debugPrint('[FCM] Foreground: ${message.notification?.title}');

      final notif = message.notification;
      if (notif == null) return;

      // Lưu vào danh sách
      final appNotif = AppNotification(
        id: message.messageId ?? DateTime.now().toString(),
        title: notif.title ?? '',
        body: notif.body ?? '',
        data: message.data,
        receivedAt: DateTime.now(),
        isRead: false,
      );
      notifications.insert(0, appNotif);
      onNewNotification.add(appNotif);

      // FCM không tự show khi foreground → dùng local notification
      _localNotif.show(
        notif.hashCode,
        notif.title,
        notif.body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'high_importance_channel',
            'Thông báo quan trọng',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: jsonEncode(message.data),
      );
    });
  }

  // ─── Background: User tap notification ────────────────────────────────────
  void _handleBackgroundTap() {
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      debugPrint('[FCM] Background tap: ${message.notification?.title}');
      _addNotification(message);
      _navigate(message.data);
    });
  }

  // ─── Terminated: App mở từ notification ───────────────────────────────────
  Future<void> _handleTerminatedTap() async {
    final message = await _messaging.getInitialMessage();
    if (message != null) {
      debugPrint('[FCM] Terminated tap: ${message.notification?.title}');
      _addNotification(message);
      // Delay nhỏ để đợi widget tree sẵn sàng
      await Future.delayed(const Duration(milliseconds: 500));
      _navigate(message.data);
    }
  }

  // ─── Điều hướng theo screen payload ───────────────────────────────────────
  void _navigate(Map<String, dynamic> data) {
    final screen  = data['screen']  ?? 'home';
    final notifId = data['notifId'] ?? '';
    final type    = data['type']    ?? '';

    debugPrint('[NAV] screen=$screen | notifId=$notifId | type=$type');

    switch (screen) {
      case 'appointment_detail':
        navigatorKey.currentState?.pushNamed(
          '/appointment-detail',
          arguments: {'notifId': notifId, 'type': type},
        );
        break;
      case 'transaction_detail':
        navigatorKey.currentState?.pushNamed(
          '/transaction-detail',
          arguments: {'notifId': notifId, 'type': type},
        );
        break;
      case 'promotion_list':
        navigatorKey.currentState?.pushNamed('/promotions');
        break;
      default:
        navigatorKey.currentState?.pushNamed('/home');
    }
  }

  // ─── Token management ─────────────────────────────────────────────────────
  Future<void> _registerToken() async {
    final token = await _messaging.getToken();
    if (token == null) return;
    debugPrint('[FCM] Token: ${token.substring(0, 20)}...');

    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('fcm_token');

    if (token != saved) {
      final success = await DeviceTokenApi.register(token);
      if (success) await prefs.setString('fcm_token', token);
    }
  }

  void _onTokenRefresh(String newToken) {
    debugPrint('[FCM] Token refreshed');
    DeviceTokenApi.register(newToken);
    SharedPreferences.getInstance()
        .then((p) => p.setString('fcm_token', newToken));
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────
  void _addNotification(RemoteMessage message) {
    final notif = message.notification;
    if (notif == null) return;
    final appNotif = AppNotification(
      id: message.messageId ?? DateTime.now().toString(),
      title: notif.title ?? '',
      body: notif.body ?? '',
      data: message.data,
      receivedAt: DateTime.now(),
      isRead: false,
    );
    notifications.insert(0, appNotif);
    onNewNotification.add(appNotif);
  }

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  void markAllRead() {
    for (final n in notifications) {
      n.isRead = true;
    }
  }

  Future<String?> getToken() => _messaging.getToken();
}
