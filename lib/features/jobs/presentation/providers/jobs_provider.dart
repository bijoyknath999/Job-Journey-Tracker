import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/job_model.dart';
import '../../../../core/models/enums.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';

final jobsProvider = Provider<List<JobModel>>((ref) {
  ref.watch(dataRefreshProvider);
  final userId = ref.watch(authStateProvider).user?.id;
  if (userId == null) return [];
  return ref.watch(jobRepositoryProvider).getAll(userId);
});

final jobsFilterProvider = StateProvider<ApplicationStatus?>((ref) => null);
final jobsSearchQueryProvider = StateProvider<String>((ref) => '');

final filteredJobsProvider = Provider<List<JobModel>>((ref) {
  ref.watch(dataRefreshProvider);
  final userId = ref.watch(authStateProvider).user?.id;
  if (userId == null) return [];

  final repo = ref.watch(jobRepositoryProvider);
  final filter = ref.watch(jobsFilterProvider);
  final query = ref.watch(jobsSearchQueryProvider);

  if (query.isNotEmpty) return repo.search(userId, query);
  if (filter != null) return repo.getByStatus(userId, filter);
  return repo.getAll(userId);
});

final jobDetailProvider = Provider.family<JobModel?, String>((ref, id) {
  final repo = ref.watch(jobRepositoryProvider);
  return repo.getById(id);
});
