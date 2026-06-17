import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../../core/models/enums.dart';
import '../../../../core/models/exam_model.dart';
import '../../../../core/repositories/exam_repository.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/app_date_utils.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../../dashboard/presentation/providers/dashboard_color_provider.dart';
import '../../../../core/widgets/gradient_fab.dart';

final examsProvider = Provider<List<ExamModel>>((ref) {
  ref.watch(dataRefreshProvider);
  final userId = ref.watch(authStateProvider).user?.id;
  if (userId == null) return [];
  return ExamRepository().getAll(userId);
});

class ExamsListScreen extends ConsumerWidget {
  const ExamsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exams = ref.watch(examsProvider);
    final colorScheme = ref.watch(currentDashboardSchemeProvider);

    return Scaffold(
      body: Column(
        children: [
          _GradientHeader(
            title: 'Exams',
            icon: Icons.quiz_rounded,
            colors: colorScheme.headerGradient,
          ),
          Expanded(
            child: exams.isEmpty
                ? EmptyState(
                    icon: Icons.quiz_outlined,
                    title: 'No exams yet',
                    subtitle: 'Add an exam to track your exam schedule',
                    actionLabel: 'Add Exam',
                    onAction: () => context.push(Routes.addExam),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                    itemCount: exams.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _ExamCard(
                      exam: exams[i],
                      cardGradient: colorScheme.cardGradient,
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: GradientFab(
        gradient: colorScheme.cardGradient,
        icon: Icons.add_rounded,
        label: 'Add Exam',
        onPressed: () => context.push(Routes.addExam),
      ),
    );
  }
}

class _GradientHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Color> colors;

  const _GradientHeader({
    required this.title,
    required this.icon,
    required this.colors,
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
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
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
      ),
    );
  }
}

class _ExamCard extends StatelessWidget {
  final ExamModel exam;
  final List<Color> cardGradient;

  const _ExamCard({required this.exam, required this.cardGradient});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCard : AppColors.lightCard;
    final cardBorder = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () => context.push('/exams/${exam.id}'),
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
                // Accent strip
                Container(
                  width: 4,
                  decoration: const BoxDecoration(
                    color: AppColors.statusExam,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(18),
                      bottomLeft: Radius.circular(18),
                    ),
                  ),
                ),
                // Icon
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: cardGradient,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.statusExam.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.quiz_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
                // Content
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 14, 14, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          exam.examName,
                          style: AppTextStyles.titleLarge.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          exam.company,
                          style: AppTextStyles.bodySmall
                              .copyWith(color: AppColors.grey500),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 9, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.statusExam
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                exam.examType.label,
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: AppColors.statusExam,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (exam.examDate != null) ...[
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.schedule_rounded,
                                size: 13,
                                color: AppColors.grey400,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  AppDateUtils.formatDate(exam.examDate),
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.grey500,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        ),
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
