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
    final allJobs = ref.watch(jobsProvider);
    final selectedFilter = ref.watch(jobsFilterProvider);
    final colorScheme = ref.watch(currentDashboardSchemeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBackground : AppColors.lightBackground;

    return Scaffold(
      body: Column(
        children: [
          // ── Gradient header ────────────────────────────
          _Header(
            total: allJobs.length,
            colors: colorScheme.headerGradient,
            primaryColor: colorScheme.primaryColor,
            onAnalytics: () => context.push(Routes.analytics),
          ),

          // ── Search + filters ───────────────────────────
          Container(
            color: bg,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: _SearchBar(
                    controller: _searchCtrl,
                    onChanged: (q) =>
                        ref.read(jobsSearchQueryProvider.notifier).state = q,
                  ),
                ),
                _FilterRow(
                  selected: selectedFilter,
                  primaryColor: colorScheme.primaryColor,
                  onSelect: (f) =>
                      ref.read(jobsFilterProvider.notifier).state = f,
                ),
              ],
            ),
          ),

          // ── Job list ───────────────────────────────────
          Expanded(
            child: jobs.isEmpty
                ? EmptyState(
                    icon: Icons.work_outline_rounded,
                    title: selectedFilter != null
                        ? 'No ${selectedFilter.label} jobs'
                        : 'No jobs yet',
                    subtitle: selectedFilter != null
                        ? 'Try a different filter'
                        : 'Add your first job application to get started',
                    actionLabel: 'Add Job',
                    onAction: () => context.push(Routes.addJob),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                    itemCount: jobs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (ctx, i) => _JobCard(
                      job: jobs[i],
                      primaryColor: colorScheme.primaryColor,
                    ),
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

// ── Header ─────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final int total;
  final List<Color> colors;
  final Color primaryColor;
  final VoidCallback onAnalytics;

  const _Header({
    required this.total,
    required this.colors,
    required this.primaryColor,
    required this.onAnalytics,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 16, 20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Jobs',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    Text(
                      '$total application${total == 1 ? '' : 's'}',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.white.withValues(alpha: 0.70),
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onAnalytics,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.analytics_outlined,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Search bar ─────────────────────────────────────────────────────

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _SearchBar({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        boxShadow: isDark
            ? null
            : const [BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: AppTextStyles.bodySmall,
        decoration: InputDecoration(
          hintText: 'Search title, company...',
          hintStyle: AppTextStyles.bodySmall.copyWith(color: AppColors.grey400),
          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.grey400, size: 18),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, color: AppColors.grey400, size: 16),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                )
              : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}

// ── Filter row ─────────────────────────────────────────────────────

class _FilterRow extends StatelessWidget {
  final ApplicationStatus? selected;
  final Color primaryColor;
  final ValueChanged<ApplicationStatus?> onSelect;

  const _FilterRow({
    required this.selected,
    required this.primaryColor,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        children: [
          _chip(context, 'All', selected == null, () => onSelect(null), isDark),
          ...ApplicationStatus.values.map(
            (s) => Padding(
              padding: const EdgeInsets.only(left: 8),
              child: _chip(
                context,
                s.label,
                selected == s,
                () => onSelect(selected == s ? null : s),
                isDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, String label, bool isSelected, VoidCallback onTap, bool isDark) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : (isDark ? AppColors.darkCard : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? primaryColor : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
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

// ── Job card ───────────────────────────────────────────────────────

class _JobCard extends StatelessWidget {
  final dynamic job;
  final Color primaryColor;

  const _JobCard({required this.job, required this.primaryColor});

  Color get _statusColor {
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
        return AppColors.grey400;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusColor = _statusColor;
    final initial = (job.companyName as String).isNotEmpty
        ? (job.companyName as String)[0].toUpperCase()
        : '?';

    return Material(
      color: isDark ? AppColors.darkCard : AppColors.lightCard,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => context.push('/jobs/${job.id}'),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Company avatar
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Center(
                      child: Text(
                        initial,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          color: primaryColor,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Title + company
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          job.jobTitle as String,
                          style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 1),
                        Text(
                          job.companyName as String,
                          style: AppTextStyles.labelSmall.copyWith(color: AppColors.grey500),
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

              // Deadline / location row
              if (job.deadline != null || job.location != null) ...[
                const SizedBox(height: 10),
                const Divider(height: 1, thickness: 0.8),
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (job.location != null) ...[
                      Icon(Icons.location_on_outlined, size: 13, color: AppColors.grey400),
                      const SizedBox(width: 3),
                      Flexible(
                        child: Text(
                          job.location as String,
                          style: AppTextStyles.labelSmall.copyWith(color: AppColors.grey500),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (job.deadline != null) const SizedBox(width: 14),
                    ],
                    if (job.deadline != null) ...[
                      Icon(
                        Icons.schedule_rounded,
                        size: 13,
                        color: AppDateUtils.isDeadlineSoon(job.deadline)
                            ? AppColors.warning
                            : AppColors.grey400,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        'Due ${AppDateUtils.relativeTime(job.deadline!)}',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppDateUtils.isDeadlineSoon(job.deadline)
                              ? AppColors.warning
                              : AppColors.grey500,
                        ),
                      ),
                    ],
                    const Spacer(),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      (job.applicationStatus as ApplicationStatus).label,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
