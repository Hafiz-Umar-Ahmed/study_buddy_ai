import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:study_buddy_ai/main.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:study_buddy_ai/models/topic.dart';

class FlutterLocalNotificationClass {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    final InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await flutterLocalNotificationsPlugin.initialize(initializationSettings);

    // Request all necessary permissions
    await _requestAllPermissions();
  }

  // Enhanced permission request method
  Future<void> _requestAllPermissions() async {
    debugPrint('=== Requesting Permissions ===');

    // 1. Basic notification permission
    final notificationStatus = await Permission.notification.status;
    debugPrint('Notification permission status: $notificationStatus');

    if (notificationStatus.isDenied) {
      final result = await Permission.notification.request();
      debugPrint('Notification permission request result: $result');
    }

    // 2. Schedule exact alarm permission (Android 12+)
    try {
      final exactAlarmStatus = await Permission.scheduleExactAlarm.status;
      debugPrint('Exact alarm permission status: $exactAlarmStatus');

      if (exactAlarmStatus.isDenied) {
        debugPrint('Requesting exact alarm permission...');
        final result = await Permission.scheduleExactAlarm.request();
        debugPrint('Exact alarm permission result: $result');

        // If still denied, show user how to enable it manually
        if (result.isDenied || result.isPermanentlyDenied) {
          await _showExactAlarmPermissionDialog();
        }
      }
    } catch (e) {
      debugPrint('Error requesting exact alarm permission: $e');
    }
  }

  // Show dialog to guide user to settings
  Future<void> _showExactAlarmPermissionDialog() async {
    final context = NavigationService.navigatorKey.currentContext;
    if (context != null) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Permission Required'),
            content: Text(
              'This app needs permission to schedule exact alarms for study reminders. '
              'Please enable "Alarms & reminders" in the app settings.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  openAppSettings();
                },
                child: Text('Open Settings'),
              ),
            ],
          );
        },
      );
    }
  }

  Future<void> cancelScheduledNotification({
    List<String>? topics,
    Topic? topic,
  }) async {
    if (topic != null) {
      await flutterLocalNotificationsPlugin.cancel(topic.hashCode);
    } else if (topics != null) {
      for (String id in topics) {
        await flutterLocalNotificationsPlugin.cancel(id.hashCode);
      }
    }
  }

  Future<void> scheduleSingleTopicNotification(Topic topic) async {
    if (topic.isCompleted) return;

    // Check if we have exact alarm permission first
    final hasExactAlarmPermission = await _checkExactAlarmPermission();
    DateTime now = DateTime.now();
    final dateOnly = topic.topicData.startDate;
    final scheduledDateTime = DateTime(
      dateOnly.year,
      dateOnly.month,
      dateOnly.day,
      now.hour,
      now.minute,
      30,
    );

    debugPrint('Scheduling for topic: ${topic.topicID}');
    debugPrint('Scheduled time: $scheduledDateTime');
    debugPrint('Has exact alarm permission: $hasExactAlarmPermission');

    if (scheduledDateTime.isAfter(DateTime.now())) {
      final notificationId = topic.topicID.hashCode;

      try {
        await flutterLocalNotificationsPlugin.zonedSchedule(
          notificationId,
          '📚 ${topic.topicData.topic}',
          'You have a study task starting today!',
          tz.TZDateTime.from(scheduledDateTime, tz.local),
          NotificationDetails(
            android: AndroidNotificationDetails(
              'study_tasks',
              'Study Task Reminders',
              channelDescription: 'Notifications for study task reminders',
              importance: Importance.high,
              priority: Priority.high,
              showWhen: true,
              enableVibration: true,
              playSound: true,
            ),
          ),
          // Use different schedule modes based on permission
          androidScheduleMode: hasExactAlarmPermission
              ? AndroidScheduleMode.exactAllowWhileIdle
              : AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );

        debugPrint('Notification scheduled successfully for ${topic.topicID}');
      } catch (e) {
        debugPrint('Failed to schedule notification for ${topic.topicID}: $e');

        // If exact alarm fails, try with inexact
        if (e.toString().contains('exact_alarms_not_permitted')) {
          await _scheduleInexactNotification(topic, scheduledDateTime);
        }
      }
    }
  }

  // Fallback method for inexact scheduling
  Future<void> _scheduleInexactNotification(
    Topic topic,
    DateTime scheduledDateTime,
  ) async {
    debugPrint('Scheduling inexact notification for ${topic.topicID}');

    try {
      final notificationId = topic.topicID.hashCode;

      await flutterLocalNotificationsPlugin.zonedSchedule(
        notificationId,
        '📚 ${topic.topicData.topic}',
        'You have a study task starting today! (Approximate time)',
        tz.TZDateTime.from(scheduledDateTime, tz.local),
        NotificationDetails(
          android: AndroidNotificationDetails(
            'study_tasks',
            'Study Task Reminders',
            channelDescription: 'Notifications for study task reminders',
            importance: Importance.high,
            priority: Priority.high,
            showWhen: true,
            enableVibration: true,
            playSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );

      debugPrint('Inexact notification scheduled successfully');
    } catch (e) {
      debugPrint('Failed to schedule inexact notification: $e');
    }
  }

  // Check if exact alarm permission is granted
  Future<bool> _checkExactAlarmPermission() async {
    try {
      final status = await Permission.scheduleExactAlarm.status;
      return status.isGranted;
    } catch (e) {
      debugPrint('Error checking exact alarm permission: $e');
      return false;
    }
  }

  static Future<void> requestPermission() async {
    final status = await Permission.notification.status;
    if (status.isDenied || status.isPermanentlyDenied) {
      await Permission.notification.request();
    }

    // Also request exact alarm permission
    try {
      final exactAlarmStatus = await Permission.scheduleExactAlarm.status;
      if (exactAlarmStatus.isDenied) {
        await Permission.scheduleExactAlarm.request();
      }
    } catch (e) {
      debugPrint('Error requesting exact alarm permission: $e');
    }
  }

  Future<void> showTestNotification() async {
    await flutterLocalNotificationsPlugin.show(
      0,
      'Test Title',
      'Test Body',
      NotificationDetails(
        android: AndroidNotificationDetails(
          'study_tasks',
          'Study Task Reminders',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }

  Future<void> scheduleTopicsNotifications(List<Topic> topics) async {
    debugPrint('Scheduling notifications for ${topics.length} topics');

    // Check permission first
    final hasExactAlarmPermission = await _checkExactAlarmPermission();
    debugPrint('Has exact alarm permission: $hasExactAlarmPermission');

    if (!hasExactAlarmPermission) {
      debugPrint(
        '⚠️ Exact alarm permission not granted - using inexact scheduling',
      );
    }

    for (var topic in topics) {
      if (topic.isCompleted) continue;
      DateTime now = DateTime.now();
      final dateOnly = topic.topicData.startDate;
      final scheduledDateTime = DateTime(
        dateOnly.year,
        dateOnly.month,
        dateOnly.day,
        now.hour,
        now.minute,
        30, // Set to 30 seconds from now for testing
      );

      debugPrint('Topic: ${topic.topicID}');
      debugPrint('Scheduled time: $scheduledDateTime');
      debugPrint('Is future: ${scheduledDateTime.isAfter(DateTime.now())}');

      if (scheduledDateTime.isAfter(DateTime.now())) {
        final notificationId = topic.topicID.hashCode;

        try {
          await flutterLocalNotificationsPlugin.zonedSchedule(
            notificationId,
            '📚 ${topic.topicData.topic}',
            'You have a study task starting today!',
            tz.TZDateTime.from(scheduledDateTime, tz.local),
            NotificationDetails(
              android: AndroidNotificationDetails(
                'study_tasks',
                'Study Task Reminders',
                channelDescription: 'Notifications for study task reminders',
                importance: Importance.high,
                priority: Priority.high,
                showWhen: true,
                enableVibration: true,
                playSound: true,
              ),
            ),
            // Use appropriate schedule mode based on permission
            androidScheduleMode: hasExactAlarmPermission
                ? AndroidScheduleMode.exactAllowWhileIdle
                : AndroidScheduleMode.inexactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
          );

          debugPrint(
            'Successfully scheduled notification for ${topic.topicID}',
          );
        } catch (e) {
          debugPrint(
            'Failed to schedule notification for ${topic.topicID}: $e',
          );
        }
      }
    }

    final pending = await flutterLocalNotificationsPlugin
        .pendingNotificationRequests();
    debugPrint('Total pending notifications: ${pending.length}');
  }
}

// Add this to your main.dart or create a separate file
