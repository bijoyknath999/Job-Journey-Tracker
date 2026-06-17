import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/stat_card.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../../dashboard/presentation/providers/dashboard_color_provider.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = ref.watch(authStateProvider).user?.id;
    if (userId == null) return const SizedBox();

    final colorScheme = ref.watch(currentDashboardSchemeProvider);
    final jobRepo = ref.watch(jobRepositoryProvider);
    final statusCounts = jobRepo.getStatusCounts(userId);
    final monthlyCounts = jobRepo.getMonthlyApplicationCounts(userId);
    final allJobs = jobRepo.getAll(userId);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final totalJobs = allJobs.length;
    final selected = statusCounts[ApplicationStatus.selected.name] ?? 0;
    final interviewed = (statusCounts[ApplicationStatus.interview.name] ?? 0) + selected;
    final selectionRate =
        totalJobs > 0 ? (selected / totalJobs * 100).toStringAsFixed(1) : '0';
    final interviewRate =
        totalJobs > 0 ? (interviewed / totalJobs * 100).toStringAsFixed(1) : '0';

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: colorScheme.headerGradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                      child: const Text(
                        'Analytics',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 20,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text('Overview', style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.3,
                  children: [
                    StatCard(
                      label: 'Total Applications',
                      value: totalJobs.toString(),
                      icon: Icons.work_rounded,
                      color: colorScheme.primaryColor,
                    ),
                    StatCard(
                      label: 'Selection Rate',
                      value: '$selectionRate%',
                      icon: Icons.verified_rounded,
                      color: AppColors.success,
                    ),
                    StatCard(
                      label: 'Interview Rate',
                      value: '$interviewRate%',
                      icon: Icons.people_rounded,
                      color: AppColors.info,
                    ),
                    StatCard(
                      label: 'Selected',
                      value: selected.toString(),
                      icon: Icons.star_rounded,
                      color: AppColors.warning,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text('Applications by Status',
                    style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                if (totalJobs > 0) _StatusPieChart(statusCounts: statusCounts),
                const SizedBox(height: 24),
                Text('Monthly Applications',
                    style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                if (monthlyCounts.isNotEmpty)
                  _MonthlyBarChart(monthlyCounts: monthlyCounts, barColor: colorScheme.primaryColor),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPieChart extends StatelessWidget {
  final Map<String, int> statusCounts;

  const _StatusPieChart({required this.statusCounts});

  @override
  Widget build(BuildContext context) {
    final sections = <PieChartSectionData>[];
    final colors = [
      AppColors.statusDraft,
      AppColors.statusApplied,
      AppColors.statusUnderReview,
      AppColors.statusExam,
      AppColors.statusInterview,
      AppColors.statusSelected,
      AppColors.statusRejected,
      AppColors.statusCancelled,
    ];

    var i = 0;
    for (final status in ApplicationStatus.values) {
      final count = statusCounts[status.name] ?? 0;
      if (count > 0) {
        sections.add(PieChartSectionData(
          value: count.toDouble(),
          title: count.toString(),
          color: colors[i % colors.length],
          radius: 60,
          titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ));
      }
      i++;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: sections,
                  sectionsSpace: 3,
                  centerSpaceRadius: 40,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: ApplicationStatus.values.map((s) {
                final count = statusCounts[s.name] ?? 0;
                if (count == 0) return const SizedBox.shrink();
                return _Legend(
                  label: '${s.label} ($count)',
                  color: colors[s.index % colors.length],
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final String label;
  final Color color;

  const _Legend({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: AppTextStyles.bodySmall),
      ],
    );
  }
}

class _MonthlyBarChart extends StatelessWidget {
  final Map<String, int> monthlyCounts;
  final Color barColor;

  const _MonthlyBarChart({required this.monthlyCounts, required this.barColor});

  @override
  Widget build(BuildContext context) {
    final sorted = monthlyCounts.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final last6 = sorted.length > 6 ? sorted.sublist(sorted.length - 6) : sorted;

    final maxY = last6.isEmpty
        ? 10.0
        : (last6.map((e) => e.value).reduce((a, b) => a > b ? a : b) + 2)
            .toDouble();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 200,
          child: BarChart(
            BarChartData(
              maxY: maxY,
              barGroups: last6.asMap().entries.map((e) {
                return BarChartGroupData(
                  x: e.key,
                  barRods: [
                    BarChartRodData(
                      toY: e.value.value.toDouble(),
                      color: barColor,
                      width: 20,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                );
              }).toList(),
              titlesData: FlTitlesData(
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (val, meta) {
                      final idx = val.toInt();
                      if (idx < 0 || idx >= last6.length) return const SizedBox();
                      final key = last6[idx].key;
                      final parts = key.split('-');
                      final month = int.tryParse(parts.last) ?? 0;
                      const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
                      return Text(months[month], style: AppTextStyles.labelSmall);
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: (maxY / 5).ceilToDouble(),
                    getTitlesWidget: (val, _) =>
                        Text(val.toInt().toString(), style: AppTextStyles.labelSmall),
                  ),
                ),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
            ),
          ),
        ),
      ),
    );
  }
}
