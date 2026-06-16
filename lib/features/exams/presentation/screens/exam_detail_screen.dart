import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/enums.dart';
import '../../../../core/repositories/exam_repository.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/app_date_utils.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';

class ExamDetailScreen extends ConsumerWidget {
  final String examId;

  const ExamDetailScreen({super.key, required this.examId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exam = ExamRepository().getById(examId);

    if (exam == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Exam not found')));
    }

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(exam.examName, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outlined),
            onPressed: () async {
              await ExamRepository().delete(exam.id);
              if (context.mounted) {
                ref.read(dataRefreshProvider.notifier).state++;
                Navigator.of(context).pop();
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Header(
              icon: Icons.quiz_rounded,
              title: exam.examName,
              subtitle: exam.company,
              color: AppColors.statusExam,
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _InfoRow('Exam Type', exam.examType.label),
                    if (exam.examDate != null)
                      _InfoRow('Date', AppDateUtils.formatDate(exam.examDate)),
                    if (exam.examTime != null)
                      _InfoRow('Time', AppDateUtils.formatTime(exam.examTime)),
                    if (exam.location != null)
                      _InfoRow('Location', exam.location!),
                    if (exam.notes != null)
                      _InfoRow('Notes', exam.notes!),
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

class _Header extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _Header({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.headlineMedium),
              Text(subtitle,
                  style: AppTextStyles.bodyLarge.copyWith(color: AppColors.grey500)),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.grey500)),
          Flexible(
            child: Text(value,
                style: AppTextStyles.bodyMedium, textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}
