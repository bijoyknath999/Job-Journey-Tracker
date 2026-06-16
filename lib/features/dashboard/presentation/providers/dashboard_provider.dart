import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/enums.dart';
import '../../../../core/models/job_model.dart';
import '../../../../core/models/exam_model.dart';
import '../../../../core/models/interview_model.dart';
import '../../../../core/models/reminder_model.dart';
import '../../../../core/repositories/job_repository.dart';
import '../../../../core/repositories/exam_repository.dart';
import '../../../../core/repositories/interview_repository.dart';
import '../../../../core/repositories/reminder_repository.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';

final dataRefreshProvider = StateProvider<int>((ref) => 0);

final jobRepositoryProvider = Provider<JobRepository>((ref) => JobRepository());
final examRepositoryProvider = Provider<ExamRepository>((ref) => ExamRepository());
final interviewRepositoryProvider = Provider<InterviewRepository>((ref) => InterviewRepository());
final reminderRepositoryProvider = Provider<ReminderRepository>((ref) => ReminderRepository());

class DashboardStats {
  final int totalApplications;
  final int appliedJobs;
  final int pendingPayments;
  final int upcomingExams;
  final int upcomingInterviews;
  final List<ReminderModel> todayReminders;
  final List<JobModel> recentJobs;
  final List<ExamModel> upcomingExamList;
  final List<InterviewModel> upcomingInterviewList;
  final String motivationMessage;

  const DashboardStats({
    this.totalApplications = 0,
    this.appliedJobs = 0,
    this.pendingPayments = 0,
    this.upcomingExams = 0,
    this.upcomingInterviews = 0,
    this.todayReminders = const [],
    this.recentJobs = const [],
    this.upcomingExamList = const [],
    this.upcomingInterviewList = const [],
    this.motivationMessage = '',
  });
}

final dashboardStatsProvider = Provider<DashboardStats>((ref) {
  ref.watch(dataRefreshProvider);
  final userId = ref.watch(authStateProvider).user?.id;
  if (userId == null) return const DashboardStats();

  final jobRepo = ref.watch(jobRepositoryProvider);
  final examRepo = ref.watch(examRepositoryProvider);
  final interviewRepo = ref.watch(interviewRepositoryProvider);
  final reminderRepo = ref.watch(reminderRepositoryProvider);

  final jobs = jobRepo.getAll(userId);
  final upcomingExams = examRepo.getUpcoming(userId);
  final upcomingInterviews = interviewRepo.getUpcoming(userId);
  final todayReminders = reminderRepo.getTodaysReminders(userId);
  final pendingPayments = jobRepo.getPendingPayments(userId);

  final now = DateTime.now();
  final motivation = _motivationMessages[now.day % _motivationMessages.length];

  return DashboardStats(
    totalApplications: jobs.length,
    appliedJobs: jobs.where((j) => j.applicationStatus == ApplicationStatus.applied).length,
    pendingPayments: pendingPayments.length,
    upcomingExams: upcomingExams.length,
    upcomingInterviews: upcomingInterviews.length,
    todayReminders: todayReminders,
    recentJobs: jobs.take(5).toList(),
    upcomingExamList: upcomingExams.take(3).toList(),
    upcomingInterviewList: upcomingInterviews.take(3).toList(),
    motivationMessage: motivation,
  );
});

const _motivationMessages = [
  'Every application increases your chances.',
  'Stay consistent and keep applying.',
  'Success belongs to those who never stop trying.',
  "Today's effort creates tomorrow's opportunity.",
  'Apply for one more job today.',
  'Your dream job is one application away.',
  'Keep going — the right opportunity is waiting.',
  'Persistence is the key to every career success.',
];
