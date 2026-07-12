import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:home_management_app/data/models/item.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationSettings {
  final bool enabled;
  final int leadDays;
  final int hour;
  final int minute;

  const NotificationSettings({
    this.enabled = false,
    this.leadDays = 3,
    this.hour = 9,
    this.minute = 0,
  });

  NotificationSettings copyWith({
    bool? enabled,
    int? leadDays,
    int? hour,
    int? minute,
  }) {
    return NotificationSettings(
      enabled: enabled ?? this.enabled,
      leadDays: leadDays ?? this.leadDays,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
    );
  }
}

class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  static const _expiryChannelId = 'expiry_reminders';
  static const _lowStockChannelId = 'low_stock_reminders';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  NotificationSettings _settings = const NotificationSettings();
  NotificationSettings get settings => _settings;

  /// Callback invoked when the user taps a notification.
  /// Set this from app.dart after the router is created.
  void Function(String itemId)? onTapCallback;

  Future<void> initialize() async {
    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    await _loadSettings();
  }

  void _onNotificationTapped(NotificationResponse response) {
    handleNotificationPayload(response.payload);
  }

  void handleNotificationPayload(String? itemId) {
    if (itemId != null && itemId.isNotEmpty) {
      onTapCallback?.call(itemId);
    }
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _settings = NotificationSettings(
      enabled: prefs.getBool('notification_enabled') ?? false,
      leadDays: prefs.getInt('notification_lead_days') ?? 3,
      hour: prefs.getInt('notification_hour') ?? 9,
      minute: prefs.getInt('notification_minute') ?? 0,
    );
  }

  Future<void> updateSettings(NotificationSettings newSettings) async {
    _settings = newSettings;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notification_enabled', newSettings.enabled);
    await prefs.setInt('notification_lead_days', newSettings.leadDays);
    await prefs.setInt('notification_hour', newSettings.hour);
    await prefs.setInt('notification_minute', newSettings.minute);
  }

  Future<void> scheduleForItem(Item item) async {
    await cancelForItem(item.itemId);
    if (!_settings.enabled) return;
    if (item.quantity <= 0) return;

    await _scheduleExpiryReminder(item);
    await _scheduleLowStockReminder(item);
  }

  Future<void> _scheduleExpiryReminder(Item item) async {
    if (item.expireDate == null) return;

    final notifyDate = item.expireDate!.subtract(Duration(days: _settings.leadDays));
    final scheduled = DateTime(
      notifyDate.year,
      notifyDate.month,
      notifyDate.day,
      _settings.hour,
      _settings.minute,
    );

    if (!scheduled.isAfter(DateTime.now())) return;

    await _plugin.zonedSchedule(
      _expiryNotificationId(item.itemId),
      item.name,
      '${item.name} will expire in ${_settings.leadDays} days',
      tz.TZDateTime.from(scheduled, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _expiryChannelId,
          'Expiry Reminders',
          channelDescription: 'Notifications for items about to expire',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: item.itemId,
    );
  }

  Future<void> _scheduleLowStockReminder(Item item) async {
    if (!item.isLowStock) return;

    final scheduled = _nextScheduledDateTime();
    if (scheduled == null) return;

    await _plugin.zonedSchedule(
      _lowStockNotificationId(item.itemId),
      item.name,
      '${item.name} is low on stock (${item.quantity}${item.unit.isNotEmpty ? ' ${item.unit}' : ''} left)',
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _lowStockChannelId,
          'Low Stock Reminders',
          channelDescription: 'Notifications for items that are running low',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: item.itemId,
    );
  }

  tz.TZDateTime? _nextScheduledDateTime() {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      _settings.hour,
      _settings.minute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  Future<void> cancelForItem(String itemId) async {
    await _plugin.cancel(_expiryNotificationId(itemId));
    await _plugin.cancel(_lowStockNotificationId(itemId));
  }

  Future<void> rescheduleAll(List<Item> items) async {
    await _plugin.cancelAll();
    if (!_settings.enabled) return;
    for (final item in items) {
      await scheduleForItem(item);
    }
  }

  int _expiryNotificationId(String itemId) => _notificationId('expiry::$itemId');

  int _lowStockNotificationId(String itemId) =>
      _notificationId('low-stock::$itemId');

  int _notificationId(String key) {
    return key.hashCode & 0x7FFFFFFF;
  }

  Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final granted = await android.requestNotificationsPermission();
      return granted ?? false;
    }
    return true;
  }
}
