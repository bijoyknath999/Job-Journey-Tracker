import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../../core/models/reminder_model.dart';
import '../../../../core/models/enums.dart';
import '../../../../core/repositories/reminder_repository.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/app_date_utils.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../../dashboard/presentation/providers/dashboard_color_provider.dart';
import '../../../../core/widgets/gradient_fab.dart';

final remindersProvider = Provider<List<ReminderModel>>((ref) {
  ref.watch(dataRefreshProvider);
  final userId = ref.watch(authStateProvider).user?.id;
  if (userId == null) return [];
  return ReminderRepository().getAll(userId);
});

class RemindersListScreen extends ConsumerWidget {
  const RemindersListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reminders = ref.watch(remindersProvider);
    final colorScheme = ref.watch(currentDashboardSchemeProvider);

    return Scaffold(
      body: Column(
        children: [
          _GradientHeader(
            title: 'Reminders',
            icon: Icons.notifications_rounded,
            colors: colorScheme.headerGradient,
          ),
          Expanded(
            child: reminders.isEmpty
                ? EmptyState(
                    icon: Icons.notifications_none_rounded,
                    title: 'No reminders',
                    subtitle:
                        'Add reminders to stay on top of deadlines and tasks',
                    actionLabel: 'Add Reminder',
                    onAction: () => context.push(Routes.addReminder),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                    itemCount: reminders.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _ReminderCard(
                      reminder: reminders[i],
                      primaryColor: colorScheme.primaryColor,
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: GradientFab(
        gradient: colorScheme.cardGradient,
        icon: Icons.add_rounded,
        label: 'Add Reminder',
        onPressed: () => context.push(Routes.addReminder),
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

class _ReminderCard extends StatelessWidget {
  final ReminderModel reminder;
  final Color primaryColor;

  const _ReminderCard({required this.reminder, required this.primaryColor});

  Color get _priorityColor {
    switch (reminder.priority) {
      case ReminderPriority.low:
        return AppColors.grey400;
      case ReminderPriority.medium:
        return AppColors.warning;
      case ReminderPriority.high:
        return AppColors.error;
      case ReminderPriority.critical:
        return AppColors.priorityCritical;
    }
  }

  List<Color> get _priorityGradient {
    switch (reminder.priority) {
      case ReminderPriority.low:
        return [AppColors.grey400, AppColors.grey400];
      case ReminderPriority.medium:
        return [const Color(0xFFD97706), const Color(0xFFF59E0B)];
      case ReminderPriority.high:
        return [const Color(0xFFDC2626), const Color(0xFFEF4444)];
      case ReminderPriority.critical:
        return [const Color(0xFF7C2D12), const Color(0xFF92400E)];
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCard : AppColors.lightCard;
    final cardBorder = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final priorityColor = _priorityColor;
    final gradient = _priorityGradient;

    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () => context.push('/reminders/${reminder.id}'),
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 4,
                  decoration: BoxDecoration(
                    color: priorityColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(18),
                      bottomLeft: Radius.circular(18),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: gradient,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(13),
                      boxShadow: [
                        BoxShadow(
                          color: priorityColor.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.notifications_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 14, 14, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                reminder.title,
                                style: AppTextStyles.titleLarge.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            PriorityChip(priority: reminder.priority),
                          ],
                        ),
                        if (reminder.description != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            reminder.description!,
                            style: AppTextStyles.bodySmall
                                .copyWith(color: AppColors.grey500),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: AppColors.grey400.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Icon(
                                Icons.schedule_rounded,
                                size: 12,
                                color: AppColors.grey400,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              reminder.reminderDate != null
                                  ? AppDateUtils.formatDate(reminder.reminderDate)
                                  : 'No date set',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.grey500,
                              ),
                            ),
                            if (reminder.reminderTime != null) ...[
                              const SizedBox(width: 6),
                              Text(
                                AppDateUtils.formatTime(reminder.reminderTime),
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.grey500,
                                ),
                              ),
                            ],
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: primaryColor.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                reminder.reminderType.label,
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: primaryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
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
        ),
      ),
    );
  }
}
