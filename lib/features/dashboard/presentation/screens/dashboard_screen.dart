import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/dashboard_color_scheme.dart';
import '../../../../core/widgets/stat_card.dart';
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
    final templateIndex = ref.watch(dashboardTemplateProvider);
    final name = user?.userMetadata?['full_name'] as String? ?? 'there';
    final firstName = name.split(' ').first;
    final onRefresh = () async => ref.invalidate(dashboardStatsProvider);

    return Scaffold(
      body: switch (templateIndex) {
        1 => _MinimalTemplate(
            stats: stats,
            firstName: firstName,
            colorScheme: colorScheme,
            onRefresh: onRefresh,
          ),
        2 => _BoldTemplate(
            stats: stats,
            firstName: firstName,
            colorScheme: colorScheme,
            onRefresh: onRefresh,
          ),
        3 => _CompactTemplate(
            stats: stats,
            firstName: firstName,
            colorScheme: colorScheme,
            onRefresh: onRefresh,
          ),
        4 => _ModernTemplate(
            stats: stats,
            firstName: firstName,
            colorScheme: colorScheme,
            onRefresh: onRefresh,
          ),
        _ => _ClassicTemplate(
            stats: stats,
            firstName: firstName,
            colorScheme: colorScheme,
            screenWidth: MediaQuery.sizeOf(context).width,
            onRefresh: onRefresh,
          ),
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Template 0 — Classic (original layout)
// ─────────────────────────────────────────────────────────────────

class _ClassicTemplate extends StatelessWidget {
  final dynamic stats;
  final String firstName;
  final DashboardColorScheme colorScheme;
  final double screenWidth;
  final Future<void> Function() onRefresh;

  const _ClassicTemplate({
    required this.stats,
    required this.firstName,
    required this.colorScheme,
    required this.screenWidth,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: _DashboardHeader(
              firstName: firstName,
              colorScheme: colorScheme,
              onProfile: () => context.push(Routes.profile),
              onSettings: () => context.push(Routes.settings),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _MotivationCard(message: stats.motivationMessage, colorScheme: colorScheme),
                const SizedBox(height: 28),
                _SectionHeader(title: 'Overview'),
                const SizedBox(height: 12),
                _StatsGrid(stats: stats, crossAxisCount: screenWidth > 600 ? 3 : 2),
                const SizedBox(height: 28),
                _SectionHeader(title: 'Quick Actions'),
                const SizedBox(height: 12),
                _QuickActionsRow(),
                if (stats.recentJobs.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  _SectionHeader(
                    title: 'Recent Applications',
                    onViewAll: () => context.go(Routes.jobs),
                  ),
                  const SizedBox(height: 12),
                  ...stats.recentJobs.map((job) => _RecentJobCard(job: job, colorScheme: colorScheme)),
                ],
                if (stats.todayReminders.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  _SectionHeader(
                    title: "Today's Reminders",
                    onViewAll: () => context.go(Routes.reminders),
                  ),
                  const SizedBox(height: 12),
                  ...stats.todayReminders.map(
                    (r) => _ReminderItem(title: r.title, time: r.reminderTime),
                  ),
                ],
                const SizedBox(height: 16),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Template 1 — Minimal
// Slim gradient bar, horizontal stat scroll, 2×2 action grid
// ─────────────────────────────────────────────────────────────────

class _MinimalTemplate extends StatelessWidget {
  final dynamic stats;
  final String firstName;
  final DashboardColorScheme colorScheme;
  final Future<void> Function() onRefresh;

  const _MinimalTemplate({
    required this.stats,
    required this.firstName,
    required this.colorScheme,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _SlimHeader(firstName: firstName, colorScheme: colorScheme)),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(0, 16, 0, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _HorizontalStatScroll(stats: stats, colorScheme: colorScheme),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _SectionHeader(title: 'Quick Actions'),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _QuickActionsGrid(colorScheme: colorScheme),
                ),
                if (stats.recentJobs.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _SectionHeader(
                      title: 'Recent Applications',
                      onViewAll: () => context.go(Routes.jobs),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...stats.recentJobs.map((job) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: _RecentJobCard(job: job, colorScheme: colorScheme),
                      )),
                ],
                if (stats.todayReminders.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _SectionHeader(
                      title: "Today's Reminders",
                      onViewAll: () => context.go(Routes.reminders),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...stats.todayReminders.map((r) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: _ReminderItem(title: r.title, time: r.reminderTime),
                      )),
                ],
                const SizedBox(height: 16),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _SlimHeader extends StatelessWidget {
  final String firstName;
  final DashboardColorScheme colorScheme;

  const _SlimHeader({required this.firstName, required this.colorScheme});

  Widget _circle(double size, double alpha) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: alpha),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting =
        hour < 12 ? 'Good morning' : hour < 17 ? 'Good afternoon' : 'Good evening';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBackground : AppColors.lightBackground;

    return Stack(
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colorScheme.headerGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              Positioned(top: -20, right: -20, child: _circle(130, 0.07)),
              Positioned(bottom: 14, left: -18, child: _circle(100, 0.05)),
              Positioned(top: 40, right: 90, child: _circle(44, 0.08)),
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 16, 30),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$greeting,',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.white.withValues(alpha: 0.75),
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              firstName,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(
                              Icons.settings_outlined, color: Colors.white, size: 18),
                          onPressed: () => context.push(Routes.settings),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => context.push(Routes.profile),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: Colors.white.withValues(alpha: 0.4), width: 2),
                          ),
                          child: Center(
                            child: Text(
                              firstName.isNotEmpty ? firstName[0].toUpperCase() : 'U',
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 24,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(28),
                topRight: Radius.circular(28),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HorizontalStatScroll extends StatelessWidget {
  final dynamic stats;
  final DashboardColorScheme colorScheme;

  const _HorizontalStatScroll({required this.stats, required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Total', stats.totalApplications.toString(), Icons.work_rounded, AppColors.primary),
      ('Applied', stats.appliedJobs.toString(), Icons.send_rounded, AppColors.secondary),
      ('Payments', stats.pendingPayments.toString(), Icons.payment_rounded, AppColors.warning),
      ('Exams', stats.upcomingExams.toString(), Icons.quiz_rounded, AppColors.statusExam),
      ('Interviews', stats.upcomingInterviews.toString(), Icons.people_rounded, AppColors.info),
      ('Reminders', stats.todayReminders.length.toString(), Icons.notifications_rounded, AppColors.error),
    ];

    return SizedBox(
      height: 90,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final (label, value, icon, color) = items[i];
          final isDark = Theme.of(context).brightness == Brightness.dark;
          return Container(
            width: 90,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 16),
                ),
                const Spacer(),
                Text(
                  value,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  label,
                  style: AppTextStyles.labelSmall.copyWith(
                    fontSize: 9,
                    color: AppColors.grey500,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _QuickActionsGrid extends StatelessWidget {
  final DashboardColorScheme colorScheme;

  const _QuickActionsGrid({required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    final actions = [
      (Icons.work_rounded, 'Add Job', [const Color(0xFF2563EB), const Color(0xFF3B82F6)], Routes.addJob),
      (Icons.quiz_rounded, 'Add Exam', [const Color(0xFF7C3AED), const Color(0xFF8B5CF6)], Routes.addExam),
      (Icons.people_rounded, 'Interview', [const Color(0xFF0891B2), const Color(0xFF06B6D4)], Routes.addInterview),
      (Icons.alarm_rounded, 'Reminder', [const Color(0xFFD97706), const Color(0xFFF59E0B)], Routes.addReminder),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2.4,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: actions.length,
      itemBuilder: (context, i) {
        final (icon, label, gradient, route) = actions[i];
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final cardBg = isDark ? AppColors.darkCard : AppColors.lightCard;
        final cardBorder = isDark ? AppColors.darkBorder : AppColors.lightBorder;

        return Material(
          color: cardBg,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: () => context.push(route),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: cardBorder),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: gradient,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Template 2 — Bold
// Tall gradient hero with stat badges inside, wide action buttons
// ─────────────────────────────────────────────────────────────────

class _BoldTemplate extends StatelessWidget {
  final dynamic stats;
  final String firstName;
  final DashboardColorScheme colorScheme;
  final Future<void> Function() onRefresh;

  const _BoldTemplate({
    required this.stats,
    required this.firstName,
    required this.colorScheme,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: _BoldHeader(
              firstName: firstName,
              colorScheme: colorScheme,
              totalApps: stats.totalApplications,
              interviews: stats.upcomingInterviews,
              exams: stats.upcomingExams,
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _MotivationCard(message: stats.motivationMessage, colorScheme: colorScheme),
                const SizedBox(height: 24),
                _SectionHeader(title: 'Quick Actions'),
                const SizedBox(height: 12),
                _BoldQuickActions(),
                if (stats.recentJobs.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _SectionHeader(
                    title: 'Recent Applications',
                    onViewAll: () => context.go(Routes.jobs),
                  ),
                  const SizedBox(height: 12),
                  ...stats.recentJobs.map((job) => _RecentJobCard(job: job, colorScheme: colorScheme)),
                ],
                if (stats.todayReminders.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _SectionHeader(
                    title: "Today's Reminders",
                    onViewAll: () => context.go(Routes.reminders),
                  ),
                  const SizedBox(height: 12),
                  ...stats.todayReminders.map(
                    (r) => _ReminderItem(title: r.title, time: r.reminderTime),
                  ),
                ],
                const SizedBox(height: 16),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _BoldHeader extends StatelessWidget {
  final String firstName;
  final DashboardColorScheme colorScheme;
  final int totalApps;
  final int interviews;
  final int exams;

  const _BoldHeader({
    required this.firstName,
    required this.colorScheme,
    required this.totalApps,
    required this.interviews,
    required this.exams,
  });

  Widget _circle(double size, double alpha) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: alpha),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Good morning' : hour < 17 ? 'Good afternoon' : 'Good evening';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBackground : AppColors.lightBackground;

    return Stack(
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colorScheme.headerGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              Positioned(top: -40, right: -40, child: _circle(200, 0.06)),
              Positioned(bottom: 30, left: -30, child: _circle(140, 0.05)),
              Positioned(top: 80, right: 120, child: _circle(60, 0.08)),
              SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        greeting,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          color: Colors.white.withValues(alpha: 0.75),
                          fontSize: 13,
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              icon: const Icon(Icons.settings_outlined, color: Colors.white, size: 18),
                              onPressed: () => context.push(Routes.settings),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => context.push(Routes.profile),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
                              ),
                              child: Center(
                                child: Text(
                                  firstName.isNotEmpty ? firstName[0].toUpperCase() : 'U',
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    firstName,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      _BoldStatBadge(label: 'Applications', value: totalApps.toString()),
                      const SizedBox(width: 10),
                      _BoldStatBadge(label: 'Interviews', value: interviews.toString()),
                      const SizedBox(width: 10),
                      _BoldStatBadge(label: 'Exams', value: exams.toString()),
                    ],
                  ),
                ],
              ),
            ),
          ),
            ],
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 24,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(28),
                topRight: Radius.circular(28),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BoldStatBadge extends StatelessWidget {
  final String label;
  final String value;

  const _BoldStatBadge({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Poppins',
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 9,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _BoldQuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final actions = [
      (Icons.work_rounded, 'Add Job Application', [const Color(0xFF2563EB), const Color(0xFF3B82F6)], Routes.addJob),
      (Icons.quiz_rounded, 'Schedule Exam', [const Color(0xFF7C3AED), const Color(0xFF8B5CF6)], Routes.addExam),
      (Icons.people_rounded, 'Add Interview', [const Color(0xFF0891B2), const Color(0xFF06B6D4)], Routes.addInterview),
      (Icons.alarm_rounded, 'Set Reminder', [const Color(0xFFD97706), const Color(0xFFF59E0B)], Routes.addReminder),
    ];

    return Column(
      children: actions.map((a) {
        final (icon, label, gradient, route) = a;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final cardBg = isDark ? AppColors.darkCard : AppColors.lightCard;
        final cardBorder = isDark ? AppColors.darkBorder : AppColors.lightBorder;

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          child: Material(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: () => context.push(route),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: cardBorder),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: gradient,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(icon, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        label,
                        style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.chevron_right_rounded, color: AppColors.grey400),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Template 3 — Compact
// Tiny gradient header, 3-col stats, icon-only actions, list rows
// ─────────────────────────────────────────────────────────────────

class _CompactTemplate extends StatelessWidget {
  final dynamic stats;
  final String firstName;
  final DashboardColorScheme colorScheme;
  final Future<void> Function() onRefresh;

  const _CompactTemplate({
    required this.stats,
    required this.firstName,
    required this.colorScheme,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _SlimHeader(firstName: firstName, colorScheme: colorScheme)),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _StatsGrid(stats: stats, crossAxisCount: 3, childAspectRatio: 1.3),
                const SizedBox(height: 20),
                _SectionHeader(title: 'Quick Actions'),
                const SizedBox(height: 10),
                _CompactQuickActions(),
                if (stats.recentJobs.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  _SectionHeader(
                    title: 'Recent Applications',
                    onViewAll: () => context.go(Routes.jobs),
                  ),
                  const SizedBox(height: 8),
                  ...stats.recentJobs.map((job) => _CompactJobRow(job: job)),
                ],
                if (stats.todayReminders.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  _SectionHeader(
                    title: "Today's Reminders",
                    onViewAll: () => context.go(Routes.reminders),
                  ),
                  const SizedBox(height: 8),
                  ...stats.todayReminders.map(
                    (r) => _CompactReminderRow(title: r.title, time: r.reminderTime),
                  ),
                ],
                const SizedBox(height: 16),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactQuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final actions = [
      (Icons.work_rounded, 'Job', const Color(0xFF2563EB), Routes.addJob),
      (Icons.quiz_rounded, 'Exam', const Color(0xFF7C3AED), Routes.addExam),
      (Icons.people_rounded, 'Interview', const Color(0xFF0891B2), Routes.addInterview),
      (Icons.alarm_rounded, 'Reminder', const Color(0xFFD97706), Routes.addReminder),
    ];

    return Row(
      children: actions.map((a) {
        final (icon, label, color, route) = a;
        return Expanded(
          child: GestureDetector(
            onTap: () => context.push(route),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(height: 5),
                SizedBox(
                  width: 52,
                  child: Text(
                    label,
                    style: AppTextStyles.labelSmall.copyWith(
                      fontSize: 9,
                      color: AppColors.grey500,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _CompactJobRow extends StatelessWidget {
  final dynamic job;

  const _CompactJobRow({required this.job});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: () => context.push('/jobs/${job.id}'),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  job.companyName.isNotEmpty ? job.companyName[0].toUpperCase() : '?',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    job.jobTitle,
                    style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    job.companyName,
                    style: AppTextStyles.labelSmall.copyWith(color: AppColors.grey500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            StatusChip(status: job.applicationStatus),
          ],
        ),
      ),
    );
  }
}

class _CompactReminderRow extends StatelessWidget {
  final String title;
  final String? time;

  const _CompactReminderRow({required this.title, this.time});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.notifications_rounded, color: AppColors.error, size: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (time != null)
            Text(
              AppDateUtils.formatTime(time),
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Template 4 — Modern
// Header with date panel, wide horizontal stat tiles, 2×2 action grid
// ─────────────────────────────────────────────────────────────────

class _ModernTemplate extends StatelessWidget {
  final dynamic stats;
  final String firstName;
  final DashboardColorScheme colorScheme;
  final Future<void> Function() onRefresh;

  const _ModernTemplate({
    required this.stats,
    required this.firstName,
    required this.colorScheme,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: _ModernHeader(firstName: firstName, colorScheme: colorScheme),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(0, 20, 0, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _MotivationCard(message: stats.motivationMessage, colorScheme: colorScheme),
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _SectionHeader(title: 'Overview'),
                ),
                const SizedBox(height: 10),
                _WideStatScroll(stats: stats, colorScheme: colorScheme),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _SectionHeader(title: 'Quick Actions'),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _QuickActionsGrid(colorScheme: colorScheme),
                ),
                if (stats.recentJobs.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _SectionHeader(
                      title: 'Recent Applications',
                      onViewAll: () => context.go(Routes.jobs),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...stats.recentJobs.map((job) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: _RecentJobCard(job: job, colorScheme: colorScheme),
                      )),
                ],
                const SizedBox(height: 16),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModernHeader extends StatelessWidget {
  final String firstName;
  final DashboardColorScheme colorScheme;

  const _ModernHeader({required this.firstName, required this.colorScheme});

  Widget _circle(double size, double alpha) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: alpha),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final hour = now.hour;
    final greeting = hour < 12 ? 'Good morning' : hour < 17 ? 'Good afternoon' : 'Good evening';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBackground : AppColors.lightBackground;

    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final dayName = days[now.weekday - 1];
    final monthName = months[now.month - 1];

    return Stack(
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colorScheme.headerGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              Positioned(top: -30, right: -30, child: _circle(150, 0.07)),
              Positioned(bottom: 20, left: -20, child: _circle(110, 0.05)),
              Positioned(top: 50, left: 160, child: _circle(48, 0.08)),
              SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$greeting,',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          firstName,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                        ),
                        child: Column(
                          children: [
                            Text(
                              now.day.toString(),
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                height: 1,
                              ),
                            ),
                            Text(
                              '$dayName, $monthName',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _ModernHeaderIcon(
                            icon: Icons.settings_outlined,
                            onTap: () => context.push(Routes.settings),
                          ),
                          const SizedBox(width: 8),
                          _ModernHeaderIcon(
                            icon: Icons.person_outline_rounded,
                            onTap: () => context.push(Routes.profile),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
            ],
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 24,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(28),
                topRight: Radius.circular(28),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ModernHeaderIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ModernHeaderIcon({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(icon, color: Colors.white, size: 16),
      ),
    );
  }
}

class _WideStatScroll extends StatelessWidget {
  final dynamic stats;
  final DashboardColorScheme colorScheme;

  const _WideStatScroll({required this.stats, required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Total Applications', stats.totalApplications.toString(), Icons.work_rounded, [const Color(0xFF1E3A8A), const Color(0xFF2563EB)]),
      ('Applied', stats.appliedJobs.toString(), Icons.send_rounded, [const Color(0xFF059669), const Color(0xFF10B981)]),
      ('Pending Payments', stats.pendingPayments.toString(), Icons.payment_rounded, [const Color(0xFFD97706), const Color(0xFFF59E0B)]),
      ('Upcoming Exams', stats.upcomingExams.toString(), Icons.quiz_rounded, [const Color(0xFF7C3AED), const Color(0xFF8B5CF6)]),
      ('Interviews', stats.upcomingInterviews.toString(), Icons.people_rounded, [const Color(0xFF0891B2), const Color(0xFF06B6D4)]),
      ("Today's Reminders", stats.todayReminders.length.toString(), Icons.notifications_rounded, [const Color(0xFFDC2626), const Color(0xFFEF4444)]),
    ];

    return SizedBox(
      height: 80,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final (label, value, icon, gradient) = items[i];
          final isDark = Theme.of(context).brightness == Brightness.dark;
          return Container(
            width: 150,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: gradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        value,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        label,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.grey500,
                          fontSize: 9,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Shared widgets used across templates
// ─────────────────────────────────────────────────────────────────

class _DashboardHeader extends StatelessWidget {
  final String firstName;
  final DashboardColorScheme colorScheme;
  final VoidCallback onProfile;
  final VoidCallback onSettings;

  const _DashboardHeader({
    required this.firstName,
    required this.colorScheme,
    required this.onProfile,
    required this.onSettings,
  });

  Widget _decorCircle(double size, double alpha) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: alpha),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting =
        hour < 12 ? 'Good morning' : hour < 17 ? 'Good afternoon' : 'Good evening';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBackground : AppColors.lightBackground;

    return Stack(
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colorScheme.headerGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              Positioned(top: -30, right: -30, child: _decorCircle(170, 0.07)),
              Positioned(bottom: 20, left: -20, child: _decorCircle(120, 0.05)),
              Positioned(top: 60, right: 100, child: _decorCircle(50, 0.09)),
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$greeting,',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              firstName,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(
                            Icons.settings_outlined,
                            color: Colors.white,
                            size: 20,
                          ),
                          onPressed: onSettings,
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: onProfile,
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.4),
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              firstName.isNotEmpty
                                  ? firstName[0].toUpperCase()
                                  : 'U',
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 24,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(28),
                topRight: Radius.circular(28),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MotivationCard extends StatelessWidget {
  final String message;
  final DashboardColorScheme colorScheme;

  const _MotivationCard({required this.message, required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colorScheme.cardGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primaryColor.withValues(alpha: 0.3),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DAILY MOTIVATION',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Icon(
            Icons.lightbulb_rounded,
            color: Colors.white.withValues(alpha: 0.9),
            size: 28,
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onViewAll;

  const _SectionHeader({required this.title, this.onViewAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppTextStyles.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 17,
          ),
        ),
        if (onViewAll != null)
          TextButton(
            onPressed: onViewAll,
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 36),
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: const Text('View All'),
          ),
      ],
    );
  }
}

class _StatsGrid extends StatelessWidget {
  final dynamic stats;
  final int crossAxisCount;
  final double childAspectRatio;

  const _StatsGrid({
    required this.stats,
    required this.crossAxisCount,
    this.childAspectRatio = 1.15,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        'Total Applications',
        stats.totalApplications.toString(),
        Icons.work_rounded,
        AppColors.primary,
        () => context.go(Routes.jobs),
      ),
      (
        'Applied',
        stats.appliedJobs.toString(),
        Icons.send_rounded,
        AppColors.secondary,
        () => context.go(Routes.jobs),
      ),
      (
        'Pending Payments',
        stats.pendingPayments.toString(),
        Icons.payment_rounded,
        AppColors.warning,
        () => context.go(Routes.jobs),
      ),
      (
        'Upcoming Exams',
        stats.upcomingExams.toString(),
        Icons.quiz_rounded,
        AppColors.statusExam,
        () => context.go(Routes.exams),
      ),
      (
        'Interviews',
        stats.upcomingInterviews.toString(),
        Icons.people_rounded,
        AppColors.info,
        () => context.go(Routes.interviews),
      ),
      (
        'Reminders Today',
        stats.todayReminders.length.toString(),
        Icons.notifications_rounded,
        AppColors.error,
        () => context.go(Routes.reminders),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: childAspectRatio,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) => StatCard(
        label: items[i].$1,
        value: items[i].$2,
        icon: items[i].$3,
        color: items[i].$4,
        onTap: items[i].$5,
      ),
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _QuickAction(
          icon: Icons.work_rounded,
          label: 'Add Job',
          gradient: const [Color(0xFF2563EB), Color(0xFF3B82F6)],
          color: AppColors.primary,
          onTap: () => context.push(Routes.addJob),
        ),
        const SizedBox(width: 10),
        _QuickAction(
          icon: Icons.quiz_rounded,
          label: 'Add Exam',
          gradient: const [Color(0xFF7C3AED), Color(0xFF8B5CF6)],
          color: AppColors.statusExam,
          onTap: () => context.push(Routes.addExam),
        ),
        const SizedBox(width: 10),
        _QuickAction(
          icon: Icons.people_rounded,
          label: 'Interview',
          gradient: const [Color(0xFF0891B2), Color(0xFF06B6D4)],
          color: AppColors.info,
          onTap: () => context.push(Routes.addInterview),
        ),
        const SizedBox(width: 10),
        _QuickAction(
          icon: Icons.alarm_rounded,
          label: 'Reminder',
          gradient: const [Color(0xFFD97706), Color(0xFFF59E0B)],
          color: AppColors.warning,
          onTap: () => context.push(Routes.addReminder),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final List<Color> gradient;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.gradient,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCard : AppColors.lightCard;
    final cardBorder = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Expanded(
      child: Material(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: cardBorder),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: gradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(13),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 22),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: 56,
                  child: Text(
                    label,
                    style: AppTextStyles.labelSmall.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 10,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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

class _RecentJobCard extends StatelessWidget {
  final dynamic job;
  final DashboardColorScheme colorScheme;

  const _RecentJobCard({required this.job, required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCard : AppColors.lightCard;
    final cardBorder = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return GestureDetector(
      onTap: () => context.push('/jobs/${job.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: cardBg,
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
              Container(
                width: 4,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: colorScheme.cardGradient,
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(18),
                    bottomLeft: Radius.circular(18),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: colorScheme.cardGradient,
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Center(
                          child: Text(
                            job.companyName.isNotEmpty
                                ? job.companyName[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              job.jobTitle,
                              style: AppTextStyles.titleMedium.copyWith(
                                fontWeight: FontWeight.w600,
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
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReminderItem extends StatelessWidget {
  final String title;
  final String? time;

  const _ReminderItem({required this.title, this.time});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCard : AppColors.lightCard;
    final cardBorder = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 4,
              decoration: const BoxDecoration(
                color: AppColors.error,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFEF4444), Color(0xFFF87171)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(
                        Icons.notifications_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        style: AppTextStyles.titleSmall.copyWith(
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (time != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          AppDateUtils.formatTime(time),
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
