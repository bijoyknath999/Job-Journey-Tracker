import 'package:uuid/uuid.dart';
import '../models/exam_model.dart';
import '../models/enums.dart';
import '../services/hive_service.dart';
import '../services/sync_service.dart';
import '../config/supabase_config.dart';

class ExamRepository {
  static const _uuid = Uuid();

  List<ExamModel> getAll(String userId) {
    return HiveService.examsBox.values
        .where((e) => e.userId == userId && !e.isDeleted)
        .toList()
      ..sort((a, b) => (b.examDate ?? b.createdAt)
          .compareTo(a.examDate ?? a.createdAt));
  }

  ExamModel? getById(String id) => HiveService.examsBox.get(id);

  List<ExamModel> getUpcoming(String userId) {
    final now = DateTime.now();
    return getAll(userId)
        .where((e) => e.examDate != null && e.examDate!.isAfter(now))
        .toList()
      ..sort((a, b) => a.examDate!.compareTo(b.examDate!));
  }

  Future<ExamModel> create({
    required String userId,
    required String examName,
    required String company,
    ExamType examType = ExamType.written,
    DateTime? examDate,
    String? examTime,
    String? location,
    String? notes,
    String? jobId,
  }) async {
    final exam = ExamModel(
      id: _uuid.v4(),
      userId: userId,
      examName: examName,
      company: company,
      examType: examType,
      examDate: examDate,
      examTime: examTime,
      location: location,
      notes: notes,
      jobId: jobId,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await HiveService.examsBox.put(exam.id, exam);

    await SyncService.addToQueue(
      tableName: SupabaseConfig.examsTable,
      recordId: exam.id,
      operation: 'create',
      data: exam.toJson(),
    );

    return exam;
  }

  Future<ExamModel> update(ExamModel exam) async {
    exam.updatedAt = DateTime.now();
    exam.isSynced = false;
    await HiveService.examsBox.put(exam.id, exam);

    await SyncService.addToQueue(
      tableName: SupabaseConfig.examsTable,
      recordId: exam.id,
      operation: 'update',
      data: exam.toJson(),
    );

    return exam;
  }

  Future<void> delete(String id) async {
    final exam = HiveService.examsBox.get(id);
    if (exam == null) return;
    exam.isDeleted = true;
    exam.updatedAt = DateTime.now();
    await HiveService.examsBox.put(id, exam);

    await SyncService.addToQueue(
      tableName: SupabaseConfig.examsTable,
      recordId: id,
      operation: 'delete',
      data: {'id': id},
    );
  }
}
