import 'dart:convert';
import 'package:uuid/uuid.dart';
import '../constants/hive_constants.dart';
import '../models/sync_queue_item_model.dart';
import '../models/enums.dart';
import 'hive_service.dart';
import 'supabase_service.dart';

class SyncService {
  static const _uuid = Uuid();

  static Future<void> addToQueue({
    required String tableName,
    required String recordId,
    required String operation,
    required Map<String, dynamic> data,
  }) async {
    final item = SyncQueueItemModel(
      id: _uuid.v4(),
      tableName: tableName,
      recordId: recordId,
      operation: operation,
      dataJson: jsonEncode(data),
      createdAt: DateTime.now(),
    );

    await HiveService.syncQueueBox.put(item.id, item);
  }

  static Future<void> processQueue() async {
    if (!SupabaseService.isAuthenticated) return;

    final items = HiveService.syncQueueBox.values.toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    for (final item in items) {
      try {
        final data = jsonDecode(item.dataJson) as Map<String, dynamic>;

        switch (item.operation) {
          case 'create':
          case 'update':
            await SupabaseService.upsert(item.tableName, data);
          case 'delete':
            await SupabaseService.delete(item.tableName, item.recordId);
        }

        await HiveService.syncQueueBox.delete(item.id);
      } catch (e) {
        item.retryCount++;
        item.errorMessage = e.toString();
        await item.save();
      }
    }
  }

  static Future<void> fullSync(String userId, SyncMode mode) async {
    if (mode == SyncMode.offlineOnly) return;
    if (!SupabaseService.isAuthenticated) return;

    await processQueue();
    await _downloadFromCloud(userId);
  }

  static Future<void> _downloadFromCloud(String userId) async {
    try {
      final jobs = await SupabaseService.fetchAll(
        'jobs',
        userId: userId,
        orderBy: 'updated_at',
      );

      for (final jobData in jobs) {
        // Upsert into Hive — if newer than local, replace
      }
    } catch (_) {
      // Network unavailable — skip download silently
    }
  }

  static int get pendingCount => HiveService.syncQueueBox.length;

  static bool get hasPending => pendingCount > 0;
}
