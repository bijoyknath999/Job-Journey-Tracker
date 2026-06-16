import 'package:uuid/uuid.dart';
import '../models/reminder_model.dart';
import '../models/enums.dart';
import '../services/hive_service.dart';
import '../services/sync_service.dart';
import '../config/supabase_config.dart';

class ReminderRepository {
  static const _uuid = Uuid();

  List<ReminderModel> getAll(String userId) {
    return HiveService.remindersBox.values
        .where((r) => r.userId == userId && !r.isDeleted)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  ReminderModel? getById(String id) => HiveService.remindersBox.get(id);

  List<ReminderModel> getTodaysReminders(String userId) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return getAll(userId).where((r) {
      if (r.reminderDate == null || !r.isActive) return false;
      final rDate = DateTime(
        r.reminderDate!.year,
        r.reminderDate!.month,
        r.reminderDate!.day,
      );
      return rDate == today;
    }).toList();
  }

  Future<ReminderModel> create({
    required String userId,
    required String title,
    String? description,
    DateTime? reminderDate,
    String? reminderTime,
    ReminderType reminderType = ReminderType.oneTime,
    ReminderPriority priority = ReminderPriority.medium,
    String? applyLink,
    String? notes,
    int? notificationId,
  }) async {
    final reminder = ReminderModel(
      id: _uuid.v4(),
      userId: userId,
      title: title,
      description: description,
      reminderDate: reminderDate,
      reminderTime: reminderTime,
      reminderType: reminderType,
      priority: priority,
      applyLink: applyLink,
      notes: notes,
      notificationId: notificationId,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await HiveService.remindersBox.put(reminder.id, reminder);

    await SyncService.addToQueue(
      tableName: SupabaseConfig.remindersTable,
      recordId: reminder.id,
      operation: 'create',
      data: reminder.toJson(),
    );

    return reminder;
  }

  Future<ReminderModel> update(ReminderModel reminder) async {
    reminder.updatedAt = DateTime.now();
    reminder.isSynced = false;
    await HiveService.remindersBox.put(reminder.id, reminder);

    await SyncService.addToQueue(
      tableName: SupabaseConfig.remindersTable,
      recordId: reminder.id,
      operation: 'update',
      data: reminder.toJson(),
    );

    return reminder;
  }

  Future<void> delete(String id) async {
    final reminder = HiveService.remindersBox.get(id);
    if (reminder == null) return;
    reminder.isDeleted = true;
    reminder.updatedAt = DateTime.now();
    await HiveService.remindersBox.put(id, reminder);

    await SyncService.addToQueue(
      tableName: SupabaseConfig.remindersTable,
      recordId: id,
      operation: 'delete',
      data: {'id': id},
    );
  }
}
