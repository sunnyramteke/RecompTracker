import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../app/providers.dart';
import '../core/clock.dart';
import '../data/database.dart';
import '../engine/plan_clock.dart';
import '../engine/reminders.dart';
import '../plan/plan.dart';

/// Days scheduled ahead. Content changes by day (session name, isabgol), so each
/// day is scheduled on its own; ~22 a day stays under Android's 500-alarm cap.
// shortcut: relies on the app being opened at least every 14 days to top up; add
// a WorkManager job if reminders ever run out.
const _daysAhead = 14;

final _plugin = FlutterLocalNotificationsPlugin();
bool _ready = false;

const _details = NotificationDetails(
  android: AndroidNotificationDetails(
    'reminders',
    'Reminders',
    channelDescription: 'Plan reminders through the day',
  ),
);

// shortcut: Android only (SPEC: Android first); iOS needs Darwin settings and its 64-pending cap.
bool get notificationsSupported => !kIsWeb && Platform.isAndroid;

AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
    .resolvePlatformSpecificImplementation<
      AndroidFlutterLocalNotificationsPlugin
    >();

const _standDone = 'stand_done';

/// Stand reminder with a "Done" button that logs +300 steps (07 Steps). The
/// action opens the app, so it is handled here in the foreground isolate.
const _standDetails = NotificationDetails(
  android: AndroidNotificationDetails(
    'reminders',
    'Reminders',
    channelDescription: 'Plan reminders through the day',
    actions: [
      AndroidNotificationAction(_standDone, 'Done', showsUserInterface: true),
    ],
  ),
);

AppDatabase? _db; // set by the scheduler before the first notification

/// Payload is the reminder's 'yyyy-MM-dd' date.
void _onResponse(NotificationResponse r) {
  if (r.actionId == _standDone && r.payload != null) {
    _db?.addToDaily(r.payload!, _db!.dailyLog.steps, standDoneSteps);
  }
}

Future<void> _init() async {
  if (_ready) return;
  tzdata.initializeTimeZones();
  await _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ),
    onDidReceiveNotificationResponse: _onResponse,
  );
  // The action launched the app from killed: the callback above does not fire.
  final launch = await _plugin.getNotificationAppLaunchDetails();
  if (launch?.didNotificationLaunchApp ?? false) {
    _onResponse(launch!.notificationResponse!);
  }
  await _android?.requestNotificationsPermission(); // Android 13+ asks once
  _ready = true;
}

/// Opens the system screen that allows exact alarms (Android 14+ asks the user).
Future<void> requestExactReminders() async {
  if (!notificationsSupported) return;
  await _init();
  await _android?.requestExactAlarmsPermission();
}

const _restId = 9000; // reminders use i * 100 + j (< 1500)
const _restDetails = NotificationDetails(
  android: AndroidNotificationDetails(
    'rest',
    'Rest timer',
    channelDescription: 'Rest between sets is over',
    importance: Importance.high,
    priority: Priority.high,
  ),
);

/// Notifies at [end] that the rest is over; the player schedules it when the app
/// goes to the background and cancels it on resume, skip or adjust.
Future<void> scheduleRestEnd(DateTime end) async {
  if (!notificationsSupported) return;
  await _init();
  final exact = await _android?.canScheduleExactNotifications() ?? false;
  await _plugin.zonedSchedule(
    id: _restId,
    scheduledDate: tz.TZDateTime.from(end, tz.getLocation('Asia/Kolkata')),
    notificationDetails: _restDetails,
    androidScheduleMode: exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle,
    title: 'Rest over: next set',
  );
}

Future<void> cancelRestEnd() async {
  if (!notificationsSupported || !_ready) return;
  await _plugin.cancel(id: _restId);
}

Future<void> _schedule(
  Plan plan,
  DateTime now,
  Map<String, String> settings,
  Set<String> conditions,
  Set<String> disabled,
) async {
  await _init();
  final ist = tz.getLocation('Asia/Kolkata');
  final exact = await _android?.canScheduleExactNotifications() ?? false;
  final mode = exact
      ? AndroidScheduleMode.exactAllowWhileIdle
      : AndroidScheduleMode.inexactAllowWhileIdle;
  final nights = (settings[kClassNights] ?? '').split(',').toSet();
  final standSteps = settings[kStandSteps] != '0';
  await _plugin.cancelAll();
  final today = planDateOf(now);
  for (var i = 0; i < _daysAhead; i++) {
    final date = today.add(Duration(days: i));
    final reminders = remindersFor(
      plan,
      planDay(plan, date),
      times: settings,
      conditionsMet: conditions,
      disabled: disabled,
      classNights: nights,
      waterHourly: settings[kWaterHourly] == '1',
    );
    for (final (j, r) in reminders.indexed) {
      final [h, m] = r.time.split(':').map(int.parse).toList();
      final when = tz.TZDateTime(ist, date.year, date.month, date.day, h, m);
      if (!when.isAfter(now)) continue;
      await _plugin.zonedSchedule(
        id: i * 100 + j,
        scheduledDate: when,
        notificationDetails: standSteps && r.id.startsWith('stand_')
            ? _standDetails
            : _details,
        androidScheduleMode: mode,
        title: r.title,
        body: r.body,
        payload: dateKey(date),
      );
    }
  }
}

const _reminderKeys = {kConditions, kDisabled, kClassNights};

/// Reschedules when the plan, the day, or a reminder-related setting changes.
/// Keep it alive by listening to it from the app shell.
final reminderSchedulerProvider = FutureProvider<void>((ref) async {
  if (!notificationsSupported) return;
  _db = ref.read(databaseProvider);
  final plan = await ref.watch(planProvider.future);
  ref.watch(todayProvider);
  ref.watch(
    appSettingsProvider.select(
      (s) => [
        for (final k in s.keys.toList()..sort())
          if (k.startsWith(reminderSettingPrefix) || _reminderKeys.contains(k))
            '$k=${s[k]}',
      ].join(';'),
    ),
  );
  await _schedule(
    plan,
    ref.read(clockProvider).now(), // real time even with a simulated date
    ref.read(appSettingsProvider),
    ref.read(supplementConditionsProvider),
    ref.read(disabledSupplementsProvider),
  );
});
