import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  print('Background Message: ${message.notification?.title}');
}

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // 1. Request Permission FIRST
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // 2. Initialize Local Notifications
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initSettings =
        InitializationSettings(android: androidSettings);
    await _localNotifications.initialize(initSettings);

    // 3. Foreground FCM messages (from real FCM push)
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null) {
        _showLocalNotification(message);
      }
    });

    // 4. Handle notification taps from background
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      // Add navigation logic here if needed
    });

    // 5. 🔔 Real-time Firestore Listener — shows banner for new notification docs
    //    (runs AFTER permissions are granted so banners actually appear)
    final String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      final DateTime sessionStartTime = DateTime.now();
      FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('notifications')
          .where('timestamp', isGreaterThan: sessionStartTime)
          .snapshots()
          .listen((snapshot) {
        for (var change in snapshot.docChanges) {
          if (change.type == DocumentChangeType.added) {
            final data = change.doc.data();
            _showLocalNotification(RemoteMessage(
              notification: RemoteNotification(
                title: data?['title'] ?? 'New Notification',
                body: data?['body'] ?? '',
              ),
            ));
          }
        }
      });
    }
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'onebite_main_channel',
      'Order Updates',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
    );
    const NotificationDetails platformDetails =
        NotificationDetails(android: androidDetails);
    await _localNotifications.show(
      0,
      message.notification?.title,
      message.notification?.body,
      platformDetails,
    );
  }

  Future<String?> getToken() async => await _messaging.getToken();

  // ------------------------------------------------------------------
  // 🔑  Get a short-lived OAuth2 access token from the service account
  // ------------------------------------------------------------------
  Future<String> _getAccessToken() async {
    final jsonString =
        await rootBundle.loadString('assets/service_account.json');
    final serviceAccountJson = jsonDecode(jsonString);

    final accountCredentials =
        ServiceAccountCredentials.fromJson(serviceAccountJson);

    final scopes = ['https://www.googleapis.com/auth/firebase.messaging'];

    final client =
        await clientViaServiceAccount(accountCredentials, scopes);
    final token = client.credentials.accessToken.data;
    client.close();
    return token;
  }

  // ------------------------------------------------------------------
  // 🚀  Send push notification via FCM v1 HTTP API (modern, OAuth2-based)
  // ------------------------------------------------------------------
  Future<void> sendPushNotification(
      String userFcmToken, String title, String body) async {
    try {
      // Must match "project_id" in your service_account.json
      const String projectId = 'returant-app-008';

      final String accessToken = await _getAccessToken();

      final response = await http.post(
        Uri.parse(
            'https://fcm.googleapis.com/v1/projects/$projectId/messages:send'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode({
          'message': {
            'token': userFcmToken,
            'notification': {
              'title': title,
              'body': body,
            },
            'android': {
              'priority': 'high',
              'notification': {
                'sound': 'default',
                'click_action': 'FLUTTER_NOTIFICATION_CLICK',
              },
            },
          },
        }),
      );

      if (response.statusCode == 200) {
        print('✅ Push Notification Sent Successfully');
      } else {
        print(
            '❌ Failed to send Push: ${response.statusCode} → ${response.body}');
      }
    } catch (e) {
      print('Error triggering FCM v1: $e');
    }
  }
}
