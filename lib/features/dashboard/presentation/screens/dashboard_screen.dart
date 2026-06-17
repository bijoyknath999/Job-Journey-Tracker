import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../../core/models/enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/dashboard_color_scheme.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/utils/app_date_utils.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';
import '../providers/dashboard_provider.dart';
import '../providers/dashboard_color_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(dashboardStatsProvider);
    final user = ref.watch(authStateProvider).user;
    final colorScheme = ref.watch(currentDashboardSchemeProvider);
    final name = user?.userMetadata?['full_name'] as String? ?? 'there';
    final firstName = name.split(' ').first;
    final hasAnyRecent = stats.recentJobs.isNotEmpty ||
        stats.recentExams.isNotEmpty ||
        stats.recentInterviews.isNotEmpty ||
        stats.recentReminders.isNotEmpty;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(dashboardStatsProvider),
        color: colorScheme.primaryColor,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          children: [
            _Header(firstName: firstName, colorScheme: colorScheme, stats: stats),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // ── Quick Actions ──────────────────────────────
                  _Label(title: 'Quick Actions'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _ActionTile(
                        icon: Icons.work_outline_rounded,
                        label: 'Add Job',
                        color: colorScheme.primaryColor,
                        onTap: () => context.push(Routes.addJob),
                      ),
                      const SizedBox(width: 10),
                      _ActionTile(
                        icon: Icons.quiz_rounded,
                        label: 'Add Exam',
                        color: AppColors.statusExam,
                        onTap: () => context.push(Routes.addExam),
                      ),
                      const SizedBox(width: 10),
                      _ActionTile(
                        icon: Icons.people_outline_rounded,
                        label: 'Interview',
                        color: AppColors.statusInterview,
                        onTap: () => context.push(Routes.addInterview),
                      ),
                      const SizedBox(width: 10),
                      _ActionTile(
                        icon: Icons.alarm_add_rounded,
                        label: 'Reminder',
                        color: AppColors.warning,
                        onTap: () => context.push(Routes.addReminder),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ── Motivation ─────────────────────────────────
                  _MotivationCard(message: stats.motivationMessage, colorScheme: colorScheme),

                  // ── Recently Added ─────────────────────────────
                  if (hasAnyRecent) ...[
                    const SizedBox(height: 28),
                    _Label(title: 'Recently Added'),
                    const SizedBox(height: 14),

                    if (stats.recentJobs.isNotEmpty) ...[
                      _CategoryHeader(
                        label: 'Jobs',
                        icon: Icons.work_rounded,
                        color: colorScheme.primaryColor,
                        onSeeAll: () => context.go(Routes.jobs),
                      ),
                      const SizedBox(height: 8),
                      ...stats.recentJobs.map((job) => _JobItem(job: job, colorScheme: colorScheme)),
                      const SizedBox(height: 16),
                    ],

                    if (stats.recentExams.isNotEmpty) ...[
                      _CategoryHeader(
                        label: 'Exams',
                        icon: Icons.quiz_rounded,
                        color: AppColors.statusExam,
                        onSeeAll: () => context.go(Routes.exams),
                      ),
                      const SizedBox(height: 8),
                      ...stats.recentExams.map((e) => _RowItem(
                            icon: Icons.quiz_rounded,
                            iconColor: AppColors.statusExam,
                            title: e.examName,
                            subtitle: e.company.isNotEmpty ? e.company : AppDateUtils.formatDate(e.examDate),
                            tag: e.examType.label,
                            tagColor: AppColors.statusExam,
                          )),
                      const SizedBox(height: 16),
                    ],

                    if (stats.recentInterviews.isNotEmpty) ...[
                      _CategoryHeader(
                        label: 'Interviews',
                        icon: Icons.people_rounded,
                        color: AppColors.statusInterview,
                        onSeeAll: () => context.go(Routes.interviews),
                      ),
                      const SizedBox(height: 8),
                      ...stats.recentInterviews.map((i) => _RowItem(
                            icon: Icons.people_outline_rounded,
                            iconColor: AppColors.statusInterview,
                            title: i.company,
                            subtitle: AppDateUtils.formatDate(i.interviewDate),
                            tag: i.status.label,
                            tagColor: AppColors.statusInterview,
                          )),
                      const SizedBox(height: 16),
                    ],

                    if (stats.recentReminders.isNotEmpty) ...[
                      _CategoryHeader(
                        label: 'Reminders',
                        icon: Icons.notifications_rounded,
                        color: AppColors.warning,
                        onSeeAll: () => context.go(Routes.reminders),
                      ),
                      const SizedBox(height: 8),
                      ...stats.recentReminders.map((r) => _RowItem(
                            icon: Icons.alarm_rounded,
                            iconColor: AppColors.warning,
                            title: r.title,
                            subtitle: AppDateUtils.formatTime(r.reminderTime),
                            tag: r.priority.label,
                            tagColor: AppColors.warning,
                          )),
                    ],
                  ],

                  // ── Today's Reminders ──────────────────────────
                  if (stats.todayReminders.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    _Label(
                      title: "Today's Reminders",
                      action: 'See all',
                      onAction: () => context.go(Routes.reminders),
                    ),
                    const SizedBox(height: 10),
                    ...stats.todayReminders.map((r) => _RowItem(
                          icon: Icons.alarm_rounded,
                          iconColor: AppColors.warning,
                          title: r.title,
                          subtitle: AppDateUtils.formatTime(r.reminderTime),
                        )),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Hero header ─────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final String firstName;
  final DashboardColorScheme colorScheme;
  final DashboardStats stats;

  const _Header({required this.firstName, required this.colorScheme, required this.stats});

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Good morning' : hour < 17 ? 'Good afternoon' : 'Good evening';

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colorScheme.headerGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(top: -50, right: -50, child: _Bubble(200, 0.07)),
          Positioned(bottom: 30, left: -30, child: _Bubble(150, 0.05)),
          Positioned(top: 70, right: 110, child: _Bubble(55, 0.10)),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              greeting,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.white.withValues(alpha: 0.75),
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              firstName,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _CircleBtn(icon: Icons.person_outline_rounded, onTap: () => context.push(Routes.profile)),
                      const SizedBox(width: 8),
                      _CircleBtn(icon: Icons.settings_outlined, onTap: () => context.push(Routes.settings)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      _StatPill(label: 'Applied', value: stats.totalApplications, icon: Icons.work_rounded),
                      const SizedBox(width: 8),
                      _StatPill(label: 'Exams', value: stats.upcomingExams, icon: Icons.quiz_rounded),
                      const SizedBox(width: 8),
                      _StatPill(label: 'Interviews', value: stats.upcomingInterviews, icon: Icons.people_rounded),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final double size;
  final double alpha;
  const _Bubble(this.size, this.alpha);

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: alpha)),
      );
}

class _CircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), shape: BoxShape.circle),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      );
}

class _StatPill extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  const _StatPill({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.white, size: 12),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: Colors.white.withValues(alpha: 0.80),
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '$value',
              style: const TextStyle(
                fontFamily: 'Poppins',
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Motivation card ────────────────────────────────────────────────

class _MotivationCard extends StatelessWidget {
  final String message;
  final DashboardColorScheme colorScheme;
  const _MotivationCard({required this.message, required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.primaryColor.withValues(alpha: isDark ? 0.18 : 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.primaryColor.withValues(alpha: 0.20)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: colorScheme.cardGradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(Icons.lightbulb_outline_rounded, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w500, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Section label ─────────────────────────────────────────────────

class _Label extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const _Label({required this.title, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w700)),
        if (action != null && onAction != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              action!,
              style: AppTextStyles.labelSmall.copyWith(color: AppColors.grey500, fontWeight: FontWeight.w600),
            ),
          ),
      ],
    );
  }
}

// ── Category sub-header ───────────────────────────────────────────

class _CategoryHeader extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onSeeAll;
  const _CategoryHeader({required this.label, required this.icon, required this.color, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: color, size: 14),
        ),
        const SizedBox(width: 8),
        Text(label, style: AppTextStyles.labelMedium.copyWith(color: color, fontWeight: FontWeight.w700)),
        const Spacer(),
        GestureDetector(
          onTap: onSeeAll,
          child: Text('See all', style: AppTextStyles.labelSmall.copyWith(color: AppColors.grey500, fontWeight: FontWeight.w500)),
        ),
      ],
    );
  }
}

// ── Quick action tile ─────────────────────────────────────────────

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionTile({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 78,
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : AppColors.lightCard,
            borderRadius: BorderRadius.circular(14),
            boxShadow: isDark
                ? null
                : [BoxShadow(color: color.withValues(alpha: 0.07), blurRadius: 8, offset: const Offset(0, 3))],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: AppTextStyles.labelSmall.copyWith(fontWeight: FontWeight.w600, fontSize: 10),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Job item ──────────────────────────────────────────────────────

class _JobItem extends StatelessWidget {
  final dynamic job;
  final DashboardColorScheme colorScheme;
  const _JobItem({required this.job, required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final initial = (job.companyName as String).isNotEmpty ? (job.companyName as String)[0].toUpperCase() : '?';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(13),
        boxShadow: isDark ? null : const [BoxShadow(color: Color(0x07000000), blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colorScheme.primaryColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                initial,
                style: TextStyle(fontFamily: 'Poppins', color: colorScheme.primaryColor, fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(job.jobTitle as String, style: AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(job.companyName as String, style: AppTextStyles.labelSmall.copyWith(color: AppColors.grey500), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusChip(status: job.applicationStatus),
        ],
      ),
    );
  }
}

// ── Generic row item ──────────────────────────────────────────────

class _RowItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final String? tag;
  final Color? tagColor;

  const _RowItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
    this.tag,
    this.tagColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(13),
        boxShadow: isDark ? null : const [BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.12), shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 17),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Text(subtitle!, style: AppTextStyles.labelSmall.copyWith(color: AppColors.grey500)),
              ],
            ),
          ),
          if (tag != null && tagColor != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: tagColor!.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
              child: Text(
                tag!,
                style: AppTextStyles.labelSmall.copyWith(color: tagColor, fontWeight: FontWeight.w600, fontSize: 10),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
