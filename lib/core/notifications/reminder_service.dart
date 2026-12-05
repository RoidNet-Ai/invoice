import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../l10n/strings.dart';
import '../models/models.dart';

/// Local due-date reminders. Fully offline: no server, no account.
/// Schedules one notification on the due date and one 3 days later for
/// every unpaid invoice, reconciled on every state change.
class ReminderService {
  ReminderService._();
  static final ReminderService instance = ReminderService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _channelId = 'due_reminders';

  Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (e) {
      debugPrint('Timezone lookup failed, using UTC: $e');
    }
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(settings);
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            _channelId,
            'Due-date reminders',
            description: 'Reminders when invoices are due or overdue',
            importance: Importance.high,
          ),
        );
    _ready = true;
  }

  /// Runtime permission (Android 13+). Returns true when notifications
  /// are allowed.
  Future<bool> requestPermission() async {
    await init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final granted = await android?.requestNotificationsPermission();
    return granted ?? true;
  }

  int _dueId(String docId) => docId.hashCode & 0x3FFFFFFF;
  int _overdueId(String docId) => (docId.hashCode & 0x3FFFFFFF) + 0x40000000;

  tz.TZDateTime _at(String dateKeyStr, int hour) {
    final d = parseDateKey(dateKeyStr);
    return tz.TZDateTime(tz.local, d.year, d.month, d.day, hour);
  }

  Future<void> cancelAll() async {
    if (!_ready) return;
    await _plugin.cancelAll();
  }

  /// Cancel everything and reschedule from the current document list.
  Future<void> syncDocs(List<InvoiceDocument> docs, Strings s) async {
    if (!_ready) return;
    await _plugin.cancelAll();
    final now = tz.TZDateTime.now(tz.local);
    for (final d in docs) {
      if (d.type != DocType.invoice ||
          d.dueDate.isEmpty ||
          d.status == DocStatus.paid ||
          d.status == DocStatus.cancelled ||
          d.status == DocStatus.draft) {
        continue;
      }
      final title = s.t('notifDueTitle');
      final body = s.t('notifDueBody', {
        'number': d.number,
        'client': d.clientName,
      });
      final dueAt = _at(d.dueDate, 9);
      if (dueAt.isAfter(now)) {
        await _schedule(_dueId(d.id), title, body, dueAt);
      }
      final lateAt = _at(d.dueDate, 9).add(const Duration(days: 3));
      if (lateAt.isAfter(now)) {
        await _schedule(
          _overdueId(d.id),
          s.t('notifOverdueTitle'),
          s.t('notifOverdueBody', {'number': d.number, 'client': d.clientName}),
          lateAt,
        );
      }
    }
  }

  Future<void> _schedule(int id, String title, String body, tz.TZDateTime at) {
    return _plugin.zonedSchedule(
      id,
      title,
      body,
      at,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          'Due-date reminders',
          channelDescription: 'Reminders when invoices are due or overdue',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }
}
