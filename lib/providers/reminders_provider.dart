import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/reminder_model.dart';

class RemindersProvider with ChangeNotifier {
  List<Reminder> _reminders = [];
  final _uuid = const Uuid();

  List<Reminder> get reminders => _reminders;

  List<Reminder> get activeReminders =>
      _reminders.where((r) => !r.isDismissed).toList()
        ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

  List<Reminder> get overdueReminders =>
      _reminders.where((r) => r.isOverdue).toList();

  List<Reminder> get todayReminders =>
      _reminders.where((r) => r.isToday && !r.isDismissed).toList();

  int get unreadCount => _reminders.where((r) => !r.isRead && !r.isDismissed).length;

  Future<void> loadReminders() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('reminders');
    if (data != null) {
      final List decoded = jsonDecode(data);
      _reminders = decoded.map((e) => Reminder.fromJson(e)).toList();
    } else {
      _reminders = _getSampleReminders();
      await saveReminders();
    }
    notifyListeners();
  }

  Future<void> saveReminders() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('reminders', jsonEncode(_reminders.map((r) => r.toJson()).toList()));
  }

  Future<void> addReminder(Reminder reminder) async {
    _reminders.add(reminder);
    await saveReminders();
    notifyListeners();
  }

  Future<void> markAsRead(String id) async {
    final idx = _reminders.indexWhere((r) => r.id == id);
    if (idx >= 0) {
      _reminders[idx].isRead = true;
      await saveReminders();
      notifyListeners();
    }
  }

  Future<void> dismiss(String id) async {
    final idx = _reminders.indexWhere((r) => r.id == id);
    if (idx >= 0) {
      _reminders[idx].isDismissed = true;
      await saveReminders();
      notifyListeners();
    }
  }

  Future<void> deleteReminder(String id) async {
    _reminders.removeWhere((r) => r.id == id);
    await saveReminders();
    notifyListeners();
  }

  String generateId() => _uuid.v4();

  List<Reminder> _getSampleReminders() => [];
}
