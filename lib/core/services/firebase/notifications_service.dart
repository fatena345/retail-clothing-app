import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geeta/core/constants/enum.dart';
import 'package:geeta/core/routes/app_routes.dart';
import 'package:geeta/core/services/sqflite/sqflite_service.dart';
import 'package:geeta/model/notification/notification_model.dart';
import 'package:geeta/view/notification/notification_controllers/notifications_controller.dart';
import 'package:get/get.dart';

@pragma("vm:entry-point")
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // do anything
}

class NotificationsService extends GetxService {
  final SqfliteService _sqflite = Get.find();

  Future<void> saveNotification({
    required String title,
    required String body,
    required Map<String, dynamic> data,
  }) async {
    final notification = NotificationModel(
      title: title,
      body: body,
      type: data['type']?.toString() ?? 'general',
      payload: data,
      createdAt: DateTime.now(),
    );
await _sqflite.insertData(
      tableName: 'notifications',
      values: notification.toMap(),
    );
    if (Get.isRegistered<NotificationsController>()) {
  await Get.find<NotificationsController>().loadNotifications();
}
  }

  Future<List<NotificationModel>> getNotifications() async {
    final result = await _sqflite.getData(
      tableName: 'notifications',
      orderBy: 'createdAt DESC',
    );

    return result
        .map((item) => NotificationModel.fromMap(
              Map<String, dynamic>.from(item),
            ))
        .toList();
  }

  Future<void> markAsRead(int id) async {
    await _sqflite.updateData(
      tableName: 'notifications',
      values: {'isRead': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteNotification(int id) async {
    await _sqflite.deleteData(
      tableName: 'notifications',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> clearNotifications() async {
    await _sqflite.deleteData(
      tableName: 'notifications',
      where: '1 = 1',
      whereArgs: [],
    );
  }


  NotificationsService();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  
  final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();


  static const AndroidNotificationChannel _androidChannel =
      AndroidNotificationChannel(
        "geeta_products",
        "products Notifications",
        description: "Notifications about payment",
        importance: Importance.high,
      );

      static const AndroidNotificationChannel _accountChannel =
      AndroidNotificationChannel(
    'geeta_account',
    'Account Notifications',
    description: 'Notifications about your account',
    importance: Importance.high,
  );

  
  Future<void> initialize() async {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    await _requestPermissions();
    await _initializeLocalNotifications();
    await _configureForegroundMessages();
    await _configureNotificationClickHandling();
   
  }

  Future<void> _requestPermissions() async {
    await _messaging.requestPermission(
      alert: true,
      sound: true,
      badge: true,
      provisional: false,
    );
  }

  Future<void> _initializeLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    // click on notification on foreground
    await _localNotificationsPlugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (details) {
        _handleLocalNotificationClick(details.payload);
      },
    );

    await _localNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_androidChannel);
  }

  Future<void> _configureForegroundMessages() async {
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        ); 

    FirebaseMessaging.onMessage.listen((message) async {
      await _showForegroundNotification(message);
    });
  }

   // click on notification on background
  Future<void> _configureNotificationClickHandling() async {
    FirebaseMessaging.onMessageOpenedApp.listen(_handleRemoteMessageClick);
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleRemoteMessageClick(initialMessage);
    }
  }

  

  void _handleRemoteMessageClick(RemoteMessage message) {
    _navigateFromData(message.data);
  }
                                                                                                                                                                         
// عرض الاشعار لما يكون التطبيق مفتوح
Future<void> showLocal({
    required String title,  // عنوان الاشعار
    required String body, // نص الاشعار
    Map<String, dynamic> data = const {}, // بيانات اضافية ممكن نحتاجها لما يضغط المستخدم على الاشعار
    AppNotificationChannel channel = AppNotificationChannel.orders,   // القناة اللي ينتمي لها الاشعار
  }) async {
    try {
      await saveNotification(
    title: title,
    body: body,
    data: data,
  );
      final ch = _channelOf(channel);
      await _localNotificationsPlugin.show(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            ch.id,
            ch.name,
            channelDescription: ch.description,
            importance: ch.importance,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        payload: jsonEncode(data),
      );
    } catch (e) {
      debugPrint('showLocal error: $e');
    }
  }

Future<void> _showForegroundNotification(RemoteMessage message) => showLocal(
        title: message.notification?.title ?? '',
        body: message.notification?.body ?? '',
        data: message.data,
      );
  void _handleLocalNotificationClick(String? payload) {
    if (payload == null || payload.isEmpty) return;
    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map<String, dynamic>) {
        _navigateFromData(decoded);
      } else if (decoded is Map) {
        _navigateFromData(decoded.cast<String, dynamic>());
      }
    } catch (error) {
      debugPrint("error in _handleLocalNotificationClick : $error");
    }
  }

  AndroidNotificationChannel _channelOf(AppNotificationChannel c) =>
      c == AppNotificationChannel.orders ? _androidChannel : _accountChannel;

  void _navigateFromData(Map<String, dynamic> data) {
  switch (data['type']) {
    case 'order':
      Get.toNamed(AppRoutes.home); // orders
    case 'account':
      break;
    default:
      debugPrint('unknown notification type: ${data['type']}');
  }
}

   Future<String?> getToken() => _messaging.getToken();

  /// Stream لتجديد التوكن، بيشترك فيها الـ Repository
  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;

  /// عند تسجيل الخروج: نبطل التوكن القديم عشان ما توصل إشعارات
  Future<void> deleteToken() => _messaging.deleteToken();
}


