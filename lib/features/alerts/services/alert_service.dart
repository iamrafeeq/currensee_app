import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../home/services/chart_service.dart';

// ── Alert Model ───────────────────────────────────────
class RateAlert {
  final String id;
  final String fromCode;
  final String fromFlag;
  final String toCode;
  final String toFlag;
  final double targetRate;
  final String condition;
  final bool isTriggered;
  final DateTime createdAt;

  RateAlert({
    required this.id,
    required this.fromCode,
    required this.fromFlag,
    required this.toCode,
    required this.toFlag,
    required this.targetRate,
    required this.condition,
    required this.isTriggered,
    required this.createdAt,
  });

  factory RateAlert.fromFirestore(Map<String, dynamic> data, String id) {
    return RateAlert(
      id: id,
      fromCode: data['fromCode'] ?? '',
      fromFlag: data['fromFlag'] ?? '',
      toCode: data['toCode'] ?? '',
      toFlag: data['toFlag'] ?? '',
      targetRate: (data['targetRate'] as num).toDouble(),
      condition: data['condition'] ?? 'above',
      isTriggered: data['isTriggered'] ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }
}

// ── Alert Service ─────────────────────────────────────
class AlertService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final ChartService _chartService = ChartService();

  static const String _channelId = 'rate_alerts_channel';
  static const String _channelName = 'Rate Alerts';

  final FlutterLocalNotificationsPlugin _notifications =
  FlutterLocalNotificationsPlugin();

  // ── Initialize ────────────────────────────────────────
  Future<void> initNotifications() async {
    // Android settings
    const AndroidInitializationSettings android =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings =
    InitializationSettings(android: android);

    await _notifications.initialize(settings);

    // Get Android plugin
    final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
    _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      // ── Request permission (Android 13+) ─────────────
      await androidPlugin.requestNotificationsPermission();

      // ── Create channel ────────────────────────────────
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: 'Notifications for currency rate alerts',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
          enableLights: true,
        ),
      );
    }
  }

  // ── Show notification ─────────────────────────────────
  Future<void> showNotification({
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidDetails =
    AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: 'Notifications for currency rate alerts',
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,
      enableVibration: true,
      enableLights: true,
      showWhen: true,
      fullScreenIntent: true,
      visibility: NotificationVisibility.public,
    );

    const NotificationDetails details =
    NotificationDetails(android: androidDetails);

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
    );
  }

  // ── Save alert ────────────────────────────────────────
  Future<void> saveAlert({
    required String fromCode,
    required String fromFlag,
    required String toCode,
    required String toFlag,
    required double targetRate,
    required String condition,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore.collection('alerts').add({
      'uid': user.uid,
      'fromCode': fromCode,
      'fromFlag': fromFlag,
      'toCode': toCode,
      'toFlag': toFlag,
      'targetRate': targetRate,
      'condition': condition,
      'isTriggered': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // ── Delete alert ──────────────────────────────────────
  Future<void> deleteAlert(String alertId) async {
    await _firestore.collection('alerts').doc(alertId).delete();
  }

  // ── Get alerts stream ─────────────────────────────────
  Stream<List<RateAlert>> getUserAlerts() {
    final user = _auth.currentUser;
    if (user == null) return const Stream.empty();

    return _firestore
        .collection('alerts')
        .where('uid', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => RateAlert.fromFirestore(doc.data(), doc.id))
        .toList());
  }

  // ── Check alerts ──────────────────────────────────────
  Future<void> checkAlerts() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final snapshot = await _firestore
          .collection('alerts')
          .where('uid', isEqualTo: user.uid)
          .where('isTriggered', isEqualTo: false)
          .get();

      for (final doc in snapshot.docs) {
        final alert = RateAlert.fromFirestore(doc.data(), doc.id);

        // Fetch current rate
        final data = await _chartService.getWeeklyRates(
          from: alert.fromCode,
          to: alert.toCode,
        );

        if (data.isEmpty) continue;
        final currentRate = data.last.rate;

        // Check condition
        bool triggered = false;
        if (alert.condition == 'above' &&
            currentRate >= alert.targetRate) {
          triggered = true;
        } else if (alert.condition == 'below' &&
            currentRate <= alert.targetRate) {
          triggered = true;
        }

        if (triggered) {
          // Update Firestore
          await _firestore
              .collection('alerts')
              .doc(alert.id)
              .update({'isTriggered': true});

          // Show notification
          await showNotification(
            title: '🔔 Rate Alert Triggered!',
            body:
            '1 ${alert.fromCode} = $currentRate ${alert.toCode} '
                '(Your target: ${alert.targetRate})',
          );
        }
      }
    } catch (e) {
      print('Alert check error: $e');
    }
  }
}