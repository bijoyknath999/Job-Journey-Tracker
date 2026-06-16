import 'package:uuid/uuid.dart';
import '../models/job_model.dart';
import '../models/enums.dart';
import '../services/hive_service.dart';
import '../services/supabase_service.dart';
import '../services/sync_service.dart';
import '../config/supabase_config.dart';

class JobRepository {
  static const _uuid = Uuid();

  List<JobModel> getAll(String userId) {
    return HiveService.jobsBox.values
        .where((j) => j.userId == userId && !j.isDeleted)
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  JobModel? getById(String id) => HiveService.jobsBox.get(id);

  List<JobModel> getByStatus(String userId, ApplicationStatus status) {
    return getAll(userId).where((j) => j.applicationStatus == status).toList();
  }

  List<JobModel> search(String userId, String query) {
    final q = query.toLowerCase();
    return getAll(userId).where((j) {
      return j.jobTitle.toLowerCase().contains(q) ||
          j.companyName.toLowerCase().contains(q) ||
          (j.trackingNumber?.toLowerCase().contains(q) ?? false) ||
          (j.applicationId?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  List<JobModel> getUpcomingDeadlines(String userId, {int days = 7}) {
    final cutoff = DateTime.now().add(Duration(days: days));
    return getAll(userId).where((j) {
      if (j.deadline == null) return false;
      return j.deadline!.isAfter(DateTime.now()) &&
          j.deadline!.isBefore(cutoff);
    }).toList()
      ..sort((a, b) => a.deadline!.compareTo(b.deadline!));
  }

  List<JobModel> getPendingPayments(String userId) {
    return getAll(userId)
        .where((j) => j.paymentStatus == PaymentStatus.unpaid)
        .toList();
  }

  Future<JobModel> create({
    required String userId,
    required String jobTitle,
    required String companyName,
    JobCategory category = JobCategory.others,
    String? companyWebsite,
    String? applicationLink,
    String? portalName,
    String? trackingNumber,
    String? applicationId,
    double? salary,
    String? location,
    String? jobType,
    DateTime? applicationDate,
    DateTime? deadline,
    String? notes,
    double? paymentAmount,
    double? applicationFee,
    ApplicationStatus applicationStatus = ApplicationStatus.draft,
    PaymentStatus paymentStatus = PaymentStatus.notRequired,
  }) async {
    final job = JobModel(
      id: _uuid.v4(),
      userId: userId,
      jobTitle: jobTitle,
      companyName: companyName,
      category: category,
      companyWebsite: companyWebsite,
      applicationLink: applicationLink,
      portalName: portalName,
      trackingNumber: trackingNumber,
      applicationId: applicationId,
      salary: salary,
      location: location,
      jobType: jobType,
      applicationDate: applicationDate,
      deadline: deadline,
      notes: notes,
      paymentAmount: paymentAmount,
      applicationFee: applicationFee,
      applicationStatus: applicationStatus,
      paymentStatus: paymentStatus,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await HiveService.jobsBox.put(job.id, job);

    await SyncService.addToQueue(
      tableName: SupabaseConfig.jobsTable,
      recordId: job.id,
      operation: 'create',
      data: job.toJson(),
    );

    return job;
  }

  Future<JobModel> update(JobModel job) async {
    await HiveService.jobsBox.put(job.id, job);

    await SyncService.addToQueue(
      tableName: SupabaseConfig.jobsTable,
      recordId: job.id,
      operation: 'update',
      data: job.toJson(),
    );

    return job;
  }

  Future<void> delete(String id) async {
    final job = HiveService.jobsBox.get(id);
    if (job == null) return;

    job.isDeleted = true;
    job.updatedAt = DateTime.now();
    await HiveService.jobsBox.put(id, job);

    await SyncService.addToQueue(
      tableName: SupabaseConfig.jobsTable,
      recordId: id,
      operation: 'delete',
      data: {'id': id},
    );
  }

  Future<JobModel> duplicate(String id) async {
    final original = HiveService.jobsBox.get(id);
    if (original == null) throw Exception('Job not found');

    return create(
      userId: original.userId,
      jobTitle: '${original.jobTitle} (Copy)',
      companyName: original.companyName,
      category: original.category,
      companyWebsite: original.companyWebsite,
      applicationLink: original.applicationLink,
      portalName: original.portalName,
      location: original.location,
      jobType: original.jobType,
      salary: original.salary,
      notes: original.notes,
    );
  }

  Map<String, int> getStatusCounts(String userId) {
    final jobs = getAll(userId);
    final counts = <String, int>{};
    for (final status in ApplicationStatus.values) {
      counts[status.name] = jobs.where((j) => j.applicationStatus == status).length;
    }
    return counts;
  }

  Map<String, int> getMonthlyApplicationCounts(String userId) {
    final jobs = getAll(userId);
    final counts = <String, int>{};
    for (final job in jobs) {
      if (job.applicationDate == null) continue;
      final key =
          '${job.applicationDate!.year}-${job.applicationDate!.month.toString().padLeft(2, '0')}';
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return counts;
  }
}
