import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/models/enums.dart';
import '../../../../core/repositories/interview_repository.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/app_date_utils.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';

class InterviewDetailScreen extends ConsumerWidget {
  final String interviewId;

  const InterviewDetailScreen({super.key, required this.interviewId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final interview = InterviewRepository().getById(interviewId);

    if (interview == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Not found')));
    }

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(interview.company),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outlined),
            onPressed: () async {
              await InterviewRepository().delete(interview.id);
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
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(interview.company, style: AppTextStyles.headlineMedium),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.info.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(interview.status.label,
                          style: AppTextStyles.labelMedium.copyWith(color: AppColors.info)),
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    if (interview.interviewDate != null)
                      _Row('Date', AppDateUtils.formatDate(interview.interviewDate)),
                    if (interview.interviewTime != null)
                      _Row('Time', AppDateUtils.formatTime(interview.interviewTime)),
                    if (interview.location != null)
                      _Row('Location', interview.location!),
                    if (interview.contactPerson != null)
                      _Row('Contact', interview.contactPerson!),
                    if (interview.result != null)
                      _Row('Result', interview.result!),
                    if (interview.notes != null) ...[
                      const Divider(),
                      Text('Notes', style: AppTextStyles.titleMedium),
                      const SizedBox(height: 8),
                      Text(interview.notes!, style: AppTextStyles.bodyMedium),
                    ],
                  ],
                ),
              ),
            ),
            if (interview.meetingLink != null) ...[
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.videocam_rounded, color: AppColors.info),
                  title: const Text('Join Meeting'),
                  subtitle: Text(interview.meetingLink!,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: const Icon(Icons.open_in_new_rounded),
                  onTap: () => launchUrl(Uri.parse(interview.meetingLink!)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;

  const _Row(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodySmall.copyWith(color: AppColors.grey500)),
          Flexible(
            child: Text(value, style: AppTextStyles.bodyMedium, textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}
