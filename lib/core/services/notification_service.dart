import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz_data;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _reminderChannelId = 'reminders';
  static const String _reminderChannelName = 'Reminders';
  static const String _motivationChannelId = 'motivation';
  static const String _motivationChannelName = 'Daily Motivation';
  static const String _deadlineChannelId = 'deadlines';
  static const String _deadlineChannelName = 'Deadline Alerts';
  static const String _examChannelId = 'exams';
  static const String _examChannelName = 'Exam Reminders';
  static const String _interviewChannelId = 'interviews';
  static const String _interviewChannelName = 'Interview Reminders';

  static const int morningMotivationId = 1000;
  static const int eveningMotivationId = 1001;

  static Future<void> init() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    tz_data.initializeTimeZones();
    try {
      final tzInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(tzInfo.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    await _createChannels();
  }

  static Future<void> _createChannels() async {
    const channels = [
      AndroidNotificationChannel(
        _reminderChannelId,
        _reminderChannelName,
        importance: Importance.high,
      ),
      AndroidNotificationChannel(
        _motivationChannelId,
        _motivationChannelName,
        importance: Importance.defaultImportance,
      ),
      AndroidNotificationChannel(
        _deadlineChannelId,
        _deadlineChannelName,
        importance: Importance.high,
      ),
      AndroidNotificationChannel(
        _examChannelId,
        _examChannelName,
        importance: Importance.high,
      ),
      AndroidNotificationChannel(
        _interviewChannelId,
        _interviewChannelName,
        importance: Importance.high,
      ),
    ];

    final androidPlugin =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    for (final channel in channels) {
      await androidPlugin?.createNotificationChannel(channel);
    }
  }

  static void _onNotificationTap(NotificationResponse response) {
    // Handle notification tap — navigate based on payload
  }

  static Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();

    final androidGranted =
        await android?.requestNotificationsPermission() ?? true;
    final iosGranted =
        await ios?.requestPermissions(alert: true, badge: true, sound: true) ??
            true;

    return androidGranted && iosGranted;
  }

  static Future<void> showReminderNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    await _plugin.show(
      id,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _reminderChannelId,
          _reminderChannelName,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: payload,
    );
  }

  static Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String channelId = _reminderChannelId,
    String channelName = _reminderChannelName,
    String? payload,
  }) async {
    final tzDate = tz.TZDateTime.from(scheduledDate, tz.local);
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tzDate,
      NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );
  }

  static Future<void> scheduleMotivationNotification({
    required int id,
    required String message,
    required TimeOfDay time,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, time.hour, time.minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id,
      'Daily Motivation',
      message,
      scheduled,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _motivationChannelId,
          _motivationChannelName,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static Future<void> scheduleExamReminder({
    required int id,
    required String examName,
    required String company,
    required DateTime examDate,
  }) async {
    final reminderDate = examDate.subtract(const Duration(days: 1));
    if (reminderDate.isAfter(DateTime.now())) {
      await scheduleNotification(
        id: id,
        title: 'Exam Tomorrow',
        body: '$examName at $company is scheduled for tomorrow.',
        scheduledDate: reminderDate,
        channelId: _examChannelId,
        channelName: _examChannelName,
        payload: 'exam:$id',
      );
    }
  }

  static Future<void> scheduleInterviewReminder({
    required int id,
    required String company,
    required DateTime interviewDate,
  }) async {
    final reminderDate = interviewDate.subtract(const Duration(hours: 2));
    if (reminderDate.isAfter(DateTime.now())) {
      await scheduleNotification(
        id: id,
        title: 'Interview in 2 Hours',
        body: 'Your interview at $company starts in 2 hours.',
        scheduledDate: reminderDate,
        channelId: _interviewChannelId,
        channelName: _interviewChannelName,
        payload: 'interview:$id',
      );
    }
  }

  static Future<void> scheduleDeadlineReminder({
    required int id,
    required String jobTitle,
    required String company,
    required DateTime deadline,
  }) async {
    final reminderDate = deadline.subtract(const Duration(days: 1));
    if (reminderDate.isAfter(DateTime.now())) {
      await scheduleNotification(
        id: id,
        title: 'Application Deadline Tomorrow',
        body: '$jobTitle at $company deadline is tomorrow!',
        scheduledDate: reminderDate,
        channelId: _deadlineChannelId,
        channelName: _deadlineChannelName,
        payload: 'deadline:$id',
      );
    }
  }

  static Future<void> requestExactAlarmPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestExactAlarmsPermission();
  }

  static Future<void> cancelNotification(int id) =>
      _plugin.cancel(id);

  static Future<void> cancelAll() => _plugin.cancelAll();
}
