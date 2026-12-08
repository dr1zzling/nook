import 'dart:io';
import 'dart:ui';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Notifikasi sesi. Semua jadwal memakai instan absolut (UTC),
/// jadi tidak bergantung pada zona waktu perangkat.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _channelId = 'nook.sessions';
  static const _sessionNotificationId = 701;

  Future<void> init() async {
    if (_ready) return;
    // ponytail: notifikasi hanya untuk Android/iOS. Desktop tidak punya
    // implementasi plugin ini; tambah LinuxSettings kalau desktop ikut dirilis.
    if (!Platform.isAndroid && !Platform.isIOS) return;
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await android?.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelId,
        'Sesi Nook',
        description: 'Pemberitahuan selesainya sesi fokus dan istirahat.',
        importance: Importance.high,
      ),
    );
    _ready = true;
  }

  Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission();
    return granted ?? true;
  }

  Future<bool> canScheduleExact() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final allowed = await android?.canScheduleExactNotifications();
    if (allowed == false) {
      await android?.requestExactAlarmsPermission();
      return false;
    }
    return true;
  }

  Future<void> scheduleAt(
    DateTime when, {
    required String title,
    required String body,
  }) async {
    if (!_ready) return;
    await cancel();
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        'Sesi Nook',
        channelDescription: 'Pemberitahuan selesainya sesi fokus dan istirahat.',
        importance: Importance.high,
        priority: Priority.high,
        category: AndroidNotificationCategory.alarm,
        enableVibration: true,
        color: const Color(0xFF364C84),
      ),
    );
    final scheduled = tz.TZDateTime.from(when, tz.UTC);
    try {
      await _plugin.zonedSchedule(
        id: _sessionNotificationId,
        title: title,
        body: body,
        scheduledDate: scheduled,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    } catch (_) {
      // Tanpa izin alarm presisi, Android tetap mengirim notifikasi (mungkin telat).
      await _plugin.zonedSchedule(
        id: _sessionNotificationId,
        title: title,
        body: body,
        scheduledDate: scheduled,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  Future<void> showNow({required String title, required String body}) async {
    if (!_ready) return;
    await _plugin.show(
      id: _sessionNotificationId + 1,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          'Sesi Nook',
          channelDescription: 'Pemberitahuan selesainya sesi fokus dan istirahat.',
          importance: Importance.high,
          priority: Priority.high,
          enableVibration: true,
          color: Color(0xFF364C84),
        ),
      ),
    );
  }

  Future<void> cancel() async {
    if (!_ready) return;
    await _plugin.cancel(id: _sessionNotificationId);
  }
}
