import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../../core/models/enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/utils/app_date_utils.dart';
import '../providers/jobs_provider.dart';
import '../../../dashboard/presentation/providers/dashboard_color_provider.dart';
import '../../../../core/widgets/gradient_fab.dart';

class JobsListScreen extends ConsumerStatefulWidget {
  const JobsListScreen({super.key});

  @override
  ConsumerState<JobsListScreen> createState() => _JobsListScreenState();
}

class _JobsListScreenState extends ConsumerState<JobsListScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final jobs = ref.watch(filteredJobsProvider);
    final selectedFilter = ref.watch(jobsFilterProvider);
    final colorScheme = ref.watch(currentDashboardSchemeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBackground : AppColors.lightBackground;

    return Scaffold(
      body: Column(
        children: [
          // ── Header ────────────────────────────────
          _ListHeader(
            title: 'Job Applications',
            gradientColors: colorScheme.headerGradient,
            onAnalytics: () => context.push(Routes.analytics),
          ),

          // ── Search + Filters ──────────────────────
          Container(
            color: bg,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: _SearchBar(
                    controller: _searchCtrl,
                    onChanged: (q) =>
                        ref.read(jobsSearchQueryProvider.notifier).state = q,
                  ),
                ),
                _FilterChips(
                  selected: selectedFilter,
                  onSelect: (f) =>
                      ref.read(jobsFilterProvider.notifier).state = f,
                ),
              ],
            ),
          ),

          // ── List ─────────────────────────────────
          Expanded(
            child: jobs.isEmpty
                ? EmptyState(
                    icon: Icons.work_outline_rounded,
                    title: 'No jobs found',
                    subtitle: selectedFilter != null
                        ? 'No jobs with status "${selectedFilter.label}"'
                        : 'Add your first job application to get started',
                    actionLabel: 'Add Job',
                    onAction: () => context.push(Routes.addJob),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                    itemCount: jobs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (ctx, i) => _JobCard(job: jobs[i]),
                  ),
          ),
        ],
      ),
      floatingActionButton: GradientFab(
        gradient: colorScheme.cardGradient,
        icon: Icons.add_rounded,
        label: 'Add Job',
        onPressed: () => context.push(Routes.addJob),
      ),
    );
  }
}

class _ListHeader extends StatelessWidget {
  final String title;
  final List<Color> gradientColors;
  final VoidCallback onAnalytics;

  const _ListHeader({
    required this.title,
    required this.gradientColors,
    required this.onAnalytics,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 8, 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.analytics_outlined,
                  color: Colors.white,
                ),
                onPressed: onAnalytics,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _SearchBar({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: 'Search by title, company...',
          hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.grey400),
          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.grey400),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, color: AppColors.grey400),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                )
              : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          filled: false,
        ),
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  final ApplicationStatus? selected;
  final ValueChanged<ApplicationStatus?> onSelect;

  const _FilterChips({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          _chip(context, 'All', selected == null, () => onSelect(null)),
          ...ApplicationStatus.values.map(
            (s) => Padding(
              padding: const EdgeInsets.only(left: 8),
              child: _chip(
                context,
                s.label,
                selected == s,
                () => onSelect(selected == s ? null : s),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(
      BuildContext context, String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  colors: [Color(0xFF2563EB), Color(0xFF6D28D9)],
                )
              : null,
          color: isSelected
              ? null
              : Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkCard
                  : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? Colors.transparent
                : AppColors.lightBorder,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(
            color: isSelected ? Colors.white : AppColors.grey500,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _JobCard extends StatelessWidget {
  final dynamic job;

  const _JobCard({required this.job});

  Color get _accentColor {
    switch (job.applicationStatus) {
      case ApplicationStatus.selected:
        return AppColors.statusSelected;
      case ApplicationStatus.rejected:
        return AppColors.statusRejected;
      case ApplicationStatus.interview:
        return AppColors.statusInterview;
      case ApplicationStatus.exam:
        return AppColors.statusExam;
      case ApplicationStatus.underReview:
        return AppColors.statusUnderReview;
      case ApplicationStatus.applied:
        return AppColors.statusApplied;
      case ApplicationStatus.cancelled:
        return AppColors.statusCancelled;
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCard : AppColors.lightCard;
    final cardBorder = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final accent = _accentColor;
    final initial = job.companyName.isNotEmpty
        ? job.companyName[0].toUpperCase()
        : '?';

    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () => context.push('/jobs/${job.id}'),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: cardBorder),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                // Left gradient accent
                Container(
                  width: 4,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(18),
                      bottomLeft: Radius.circular(18),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    accent,
                                    accent.withValues(alpha: 0.7),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Center(
                                child: Text(
                                  initial,
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    job.jobTitle,
                                    style: AppTextStyles.titleLarge.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    job.companyName,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.grey500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusChip(status: job.applicationStatus),
                          ],
                        ),
                        if (job.deadline != null || job.location != null) ...[
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              if (job.location != null) ...[
                                Icon(
                                  Icons.location_on_outlined,
                                  size: 13,
                                  color: AppColors.grey400,
                                ),
                                const SizedBox(width: 3),
                                Flexible(
                                  child: Text(
                                    job.location,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.grey500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 12),
                              ],
                              if (job.deadline != null) ...[
                                Icon(
                                  Icons.schedule_rounded,
                                  size: 13,
                                  color: AppDateUtils.isDeadlineSoon(
                                              job.deadline)
                                      ? AppColors.warning
                                      : AppColors.grey400,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  'Due ${AppDateUtils.relativeTime(job.deadline!)}',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppDateUtils.isDeadlineSoon(
                                                job.deadline)
                                        ? AppColors.warning
                                        : AppColors.grey500,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
