import 'package:uuid/uuid.dart';
import '../models/interview_model.dart';
import '../models/enums.dart';
import '../services/hive_service.dart';
import '../services/sync_service.dart';
import '../config/supabase_config.dart';

class InterviewRepository {
  static const _uuid = Uuid();

  List<InterviewModel> getAll(String userId) {
    return HiveService.interviewsBox.values
        .where((i) => i.userId == userId && !i.isDeleted)
        .toList()
      ..sort((a, b) => (b.interviewDate ?? b.createdAt)
          .compareTo(a.interviewDate ?? a.createdAt));
  }

  InterviewModel? getById(String id) => HiveService.interviewsBox.get(id);

  List<InterviewModel> getUpcoming(String userId) {
    final now = DateTime.now();
    return getAll(userId)
        .where((i) =>
            i.interviewDate != null &&
            i.interviewDate!.isAfter(now) &&
            i.status == InterviewStatus.scheduled)
        .toList()
      ..sort((a, b) => a.interviewDate!.compareTo(b.interviewDate!));
  }

  Future<InterviewModel> create({
    required String userId,
    required String company,
    DateTime? interviewDate,
    String? interviewTime,
    String? location,
    String? meetingLink,
    String? contactPerson,
    String? notes,
    InterviewStatus status = InterviewStatus.scheduled,
    String? jobId,
  }) async {
    final interview = InterviewModel(
      id: _uuid.v4(),
      userId: userId,
      company: company,
      interviewDate: interviewDate,
      interviewTime: interviewTime,
      location: location,
      meetingLink: meetingLink,
      contactPerson: contactPerson,
      notes: notes,
      status: status,
      jobId: jobId,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await HiveService.interviewsBox.put(interview.id, interview);

    await SyncService.addToQueue(
      tableName: SupabaseConfig.interviewsTable,
      recordId: interview.id,
      operation: 'create',
      data: interview.toJson(),
    );

    return interview;
  }

  Future<InterviewModel> update(InterviewModel interview) async {
    interview.updatedAt = DateTime.now();
    interview.isSynced = false;
    await HiveService.interviewsBox.put(interview.id, interview);

    await SyncService.addToQueue(
      tableName: SupabaseConfig.interviewsTable,
      recordId: interview.id,
      operation: 'update',
      data: interview.toJson(),
    );

    return interview;
  }

  Future<void> delete(String id) async {
    final interview = HiveService.interviewsBox.get(id);
    if (interview == null) return;
    interview.isDeleted = true;
    interview.updatedAt = DateTime.now();
    await HiveService.interviewsBox.put(id, interview);

    await SyncService.addToQueue(
      tableName: SupabaseConfig.interviewsTable,
      recordId: id,
      operation: 'delete',
      data: {'id': id},
    );
  }
}
