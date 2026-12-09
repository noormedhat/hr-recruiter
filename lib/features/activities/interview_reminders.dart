import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../core/database/database_provider.dart';

enum ReminderAvailability { disabled, approximate, exact }

final interviewRemindersProvider = Provider((ref) => InterviewReminders());

final reminderSyncProvider = StreamProvider.autoDispose<void>((ref) {
  final db = ref.watch(databaseProvider);
  final reminders = ref.watch(interviewRemindersProvider);
  return db
      .customSelect(
        '''
    SELECT i.id, i.scheduled_at, i.reminder_minutes
    FROM activities i JOIN applications a ON a.id = i.application_id
    JOIN candidates c ON c.id = a.candidate_id
    JOIN jobs j ON j.id = a.job_id
    WHERE i.type = 'interview' AND i.scheduled_at IS NOT NULL
      AND i.reminder_minutes IS NOT NULL
      AND c.archived_at IS NULL AND j.archived_at IS NULL
      AND i.scheduled_at > CAST(strftime('%s','now') AS INTEGER)
    ''',
        readsFrom: {db.activities, db.applications, db.candidates, db.jobs},
      )
      .watch()
      .asyncMap(
        (rows) => reminders.reconcile({
          for (final row in rows)
            row.read<int>('id'): row
                .read<DateTime>('scheduled_at')
                .subtract(Duration(minutes: row.read<int>('reminder_minutes'))),
        }),
      );
});

class InterviewReminders {
  final _notifications = FlutterLocalNotificationsPlugin();
  Future<bool?>? _initializing;
  Future<void> _queue = Future.value();

  Future<AndroidFlutterLocalNotificationsPlugin?> _android() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
    await (_initializing ??= _notifications.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_interview_reminder'),
      ),
    ));
    return _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
  }

  Future<ReminderAvailability> availability() async {
    final android = await _android();
    if (android == null || await android.areNotificationsEnabled() != true) {
      return ReminderAvailability.disabled;
    }
    return await android.canScheduleExactNotifications() == true
        ? ReminderAvailability.exact
        : ReminderAvailability.approximate;
  }

  Future<void> requestPermission(ReminderAvailability current) async {
    final android = await _android();
    if (current == ReminderAvailability.disabled) {
      await android?.requestNotificationsPermission();
    } else if (current == ReminderAvailability.approximate) {
      await android?.requestExactAlarmsPermission();
    }
  }

  Future<void> reconcile(Map<int, DateTime> reminders) {
    final work = _queue.then((_) => _reconcile(reminders));
    _queue = work.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return work;
  }

  Future<void> _reconcile(Map<int, DateTime> reminders) async {
    if (await _android() == null) return;
    final available = await availability();
    final exact = available == ReminderAvailability.exact;
    final pending = await _notifications.pendingNotificationRequests();
    final now = DateTime.now();
    final desired = {
      if (available != ReminderAvailability.disabled)
        for (final entry in reminders.entries)
          if (entry.value.isAfter(now)) entry.key: entry.value,
    };
    String fingerprint(DateTime date) =>
        '${date.millisecondsSinceEpoch}:$exact';
    final existing = {
      for (final request in pending) request.id: request.payload,
    };
    for (final request in pending) {
      if (!desired.containsKey(request.id))
        await _notifications.cancel(id: request.id);
    }
    for (final entry in desired.entries) {
      final payload = fingerprint(entry.value);
      if (existing[entry.key] == payload) continue;
      if (!entry.value.isAfter(DateTime.now())) continue;
      await _notifications.zonedSchedule(
        id: entry.key,
        title: 'Interview reminder',
        body: 'You have an upcoming interview in HR Recruiter.',
        scheduledDate: tz.TZDateTime.from(entry.value, tz.UTC),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'interviews',
            'Interview reminders',
          ),
        ),
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        payload: payload,
      );
    }
  }
}
