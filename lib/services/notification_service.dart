// Firebase Cloud Messaging (push notifications)
// Student: ____________
import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  static const topic = 'alerts';
  StreamSubscription<RemoteMessage>? _subscription;

  /// Asks for permission and joins the alerts topic.
  /// [onForeground] is called for messages received while the app is open.
  Future<void> start(void Function(String text) onForeground) async {
    _subscription = FirebaseMessaging.onMessage.listen((message) {
      final n = message.notification;
      if (n != null) onForeground('${n.title}: ${n.body}');
    });
    try {
      await FirebaseMessaging.instance.requestPermission();
      await FirebaseMessaging.instance.subscribeToTopic(topic);
    } catch (e) {
      debugPrint('Push notifications unavailable: $e');
    }
  }

  void dispose() => _subscription?.cancel();

  Future<void> unsubscribe() async {
    try {
      await FirebaseMessaging.instance.unsubscribeFromTopic(topic);
    } catch (e) {
      debugPrint('Unsubscribe failed: $e');
    }
  }
}
