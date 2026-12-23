import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages distraction-free Exam Focus / System DND and Daily Study Reminders
/// via Android MethodChannel (`com.bengaliexamsathi.app/focus`), failing safely
/// when running on non-Android platforms or unit tests.
class FocusReminderService extends ChangeNotifier {
  FocusReminderService._();
  static final FocusReminderService instance = FocusReminderService._();

  static const MethodChannel _channel = MethodChannel(
    'com.bengaliexamsathi.app/focus',
  );

  bool _loaded = false;
  bool _autoDndInMock = false;
  bool _inAppFocusLock = true;
  bool _reminderEnabled = false;
  int _reminderHour = 20; // 8:00 PM IST default
  int _reminderMinute = 0;

  bool get autoDndInMock => _autoDndInMock;
  bool get inAppFocusLock => _inAppFocusLock;
  bool get reminderEnabled => _reminderEnabled;
  int get reminderHour => _reminderHour;
  int get reminderMinute => _reminderMinute;

  String get formattedReminderTime {
    final period = _reminderHour >= 12 ? 'PM' : 'AM';
    final h12 = _reminderHour % 12 == 0 ? 12 : _reminderHour % 12;
    final mm = _reminderMinute.toString().padLeft(2, '0');
    return '$h12:$mm $period';
  }

  Future<void> init() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    _autoDndInMock = prefs.getBool('focus_auto_dnd') ?? false;
    _inAppFocusLock = prefs.getBool('focus_in_app_lock') ?? true;
    _reminderEnabled = prefs.getBool('study_reminder_enabled') ?? false;
    _reminderHour = prefs.getInt('study_reminder_hour') ?? 20;
    _reminderMinute = prefs.getInt('study_reminder_minute') ?? 0;
    _loaded = true;
    notifyListeners();
  }

  Future<bool> hasSystemDndAccess() async {
    try {
      final res = await _channel.invokeMethod<bool>('hasDndAccess');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> openSystemDndSettings() async {
    try {
      await _channel.invokeMethod<bool>('openDndSettings');
    } catch (_) {}
  }

  Future<void> setAutoDndInMock(bool value) async {
    _autoDndInMock = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('focus_auto_dnd', value);
  }

  Future<void> setInAppFocusLock(bool value) async {
    _inAppFocusLock = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('focus_in_app_lock', value);
  }

  /// Activates or restores immersive exam bar + optional Android System DND.
  Future<bool> setExamFocusActive(bool active) async {
    await init();
    if (_inAppFocusLock) {
      try {
        await SystemChrome.setEnabledSystemUIMode(
          active ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
        );
      } catch (_) {}
    }
    if (_autoDndInMock) {
      try {
        final applied = await _channel.invokeMethod<bool>(
          'setDndEnabled',
          {'enable': active},
        );
        return applied ?? false;
      } catch (_) {
        return false;
      }
    }
    return true;
  }

  Future<void> setDailyReminder({
    required bool enabled,
    int? hour,
    int? minute,
    String title = 'Bengali Exam Sathi — Daily Study Reminder',
    String body = 'Complete today\'s 20-Q practice target and keep your streak alive!',
  }) async {
    await init();
    _reminderEnabled = enabled;
    if (hour != null) _reminderHour = hour;
    if (minute != null) _reminderMinute = minute;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('study_reminder_enabled', _reminderEnabled);
    await prefs.setInt('study_reminder_hour', _reminderHour);
    await prefs.setInt('study_reminder_minute', _reminderMinute);

    try {
      if (_reminderEnabled) {
        await _channel.invokeMethod('requestNotificationPermission');
        await _channel.invokeMethod('scheduleDailyReminder', {
          'hour': _reminderHour,
          'minute': _reminderMinute,
          'title': title,
          'body': body,
        });
      } else {
        await _channel.invokeMethod('cancelDailyReminder');
      }
    } catch (_) {}
  }
}
