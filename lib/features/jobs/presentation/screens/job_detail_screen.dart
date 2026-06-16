import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/models/enums.dart';
import '../../../../core/models/job_model.dart';
import '../../../../core/repositories/job_repository.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/app_date_utils.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';
import '../providers/jobs_provider.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';

class JobDetailScreen extends ConsumerWidget {
  final String jobId;

  const JobDetailScreen({super.key, required this.jobId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final job = ref.watch(jobDetailProvider(jobId));

    if (job == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Job not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(job.jobTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          PopupMenuButton<String>(
            onSelected: (action) => _handleAction(context, ref, action, job),
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit')),
              const PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
              const PopupMenuItem(
                value: 'delete',
                child: Text('Delete', style: TextStyle(color: AppColors.error)),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _JobHeader(job: job),
            const SizedBox(height: 20),
            _InfoCard(job: job),
            const SizedBox(height: 16),
            _ApplicationCard(job: job),
            const SizedBox(height: 16),
            _PaymentCard(job: job),
            if (job.notes != null) ...[
              const SizedBox(height: 16),
              _NotesCard(notes: job.notes!),
            ],
            if (job.applicationLink != null) ...[
              const SizedBox(height: 16),
              _LinksCard(job: job),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Future<void> _handleAction(
    BuildContext context,
    WidgetRef ref,
    String action,
    JobModel job,
  ) async {
    switch (action) {
      case 'edit':
        context.push('/jobs/${job.id}/edit');
      case 'duplicate':
        await JobRepository().duplicate(job.id);
        if (context.mounted) {
          ref.read(dataRefreshProvider.notifier).state++;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Job duplicated!')),
          );
        }
      case 'delete':
        final confirm = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Delete Application?'),
            content: const Text('This action cannot be undone.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        );

        if (confirm == true) {
          await JobRepository().delete(job.id);
          if (context.mounted) {
            ref.read(dataRefreshProvider.notifier).state++;
            context.pop();
          }
        }
    }
  }
}

class _JobHeader extends StatelessWidget {
  final JobModel job;

  const _JobHeader({required this.job});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 32,
          backgroundColor: AppColors.primary.withOpacity(0.1),
          child: Text(
            job.companyName.isNotEmpty ? job.companyName[0].toUpperCase() : '?',
            style: AppTextStyles.displaySmall.copyWith(color: AppColors.primary),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(job.jobTitle, style: AppTextStyles.headlineMedium),
              const SizedBox(height: 4),
              Text(job.companyName,
                  style: AppTextStyles.bodyLarge.copyWith(color: AppColors.grey500)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  StatusChip(status: job.applicationStatus),
                  PaymentChip(status: job.paymentStatus),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  final JobModel job;

  const _InfoCard({required this.job});

  @override
  Widget build(BuildContext context) {
    return _DetailCard(
      title: 'Details',
      children: [
        if (job.category != null)
          _InfoRow(icon: Icons.category_rounded, label: 'Category', value: job.category.label),
        if (job.location != null)
          _InfoRow(icon: Icons.location_on_outlined, label: 'Location', value: job.location!),
        if (job.jobType != null)
          _InfoRow(icon: Icons.schedule_rounded, label: 'Job Type', value: job.jobType!),
        if (job.salary != null)
          _InfoRow(
            icon: Icons.attach_money_rounded,
            label: 'Salary',
            value: '৳ ${job.salary!.toStringAsFixed(0)}',
          ),
        _InfoRow(
          icon: Icons.calendar_today_rounded,
          label: 'Created',
          value: AppDateUtils.formatDate(job.createdAt),
        ),
        if (job.applicationDate != null)
          _InfoRow(
            icon: Icons.send_rounded,
            label: 'Applied On',
            value: AppDateUtils.formatDate(job.applicationDate),
          ),
        if (job.deadline != null)
          _InfoRow(
            icon: Icons.alarm_rounded,
            label: 'Deadline',
            value: AppDateUtils.formatDate(job.deadline),
            valueColor: AppDateUtils.isDeadlineSoon(job.deadline)
                ? AppColors.warning
                : null,
          ),
      ],
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  final JobModel job;

  const _ApplicationCard({required this.job});

  @override
  Widget build(BuildContext context) {
    return _DetailCard(
      title: 'Application Info',
      children: [
        if (job.portalName != null)
          _InfoRow(icon: Icons.web_rounded, label: 'Portal', value: job.portalName!),
        if (job.trackingNumber != null)
          _InfoRow(
            icon: Icons.confirmation_number_rounded,
            label: 'Tracking No.',
            value: job.trackingNumber!,
          ),
        if (job.applicationId != null)
          _InfoRow(icon: Icons.badge_rounded, label: 'Application ID', value: job.applicationId!),
      ],
    );
  }
}

class _PaymentCard extends StatelessWidget {
  final JobModel job;

  const _PaymentCard({required this.job});

  @override
  Widget build(BuildContext context) {
    if (job.paymentStatus == PaymentStatus.notRequired &&
        job.applicationFee == null &&
        job.paymentAmount == null) {
      return const SizedBox.shrink();
    }

    return _DetailCard(
      title: 'Payment',
      children: [
        _InfoRow(
          icon: Icons.payment_rounded,
          label: 'Payment Status',
          value: job.paymentStatus.label,
        ),
        if (job.applicationFee != null)
          _InfoRow(
            icon: Icons.receipt_rounded,
            label: 'Application Fee',
            value: '৳ ${job.applicationFee!.toStringAsFixed(0)}',
          ),
        if (job.paymentAmount != null)
          _InfoRow(
            icon: Icons.account_balance_wallet_rounded,
            label: 'Amount Paid',
            value: '৳ ${job.paymentAmount!.toStringAsFixed(0)}',
          ),
      ],
    );
  }
}

class _NotesCard extends StatelessWidget {
  final String notes;

  const _NotesCard({required this.notes});

  @override
  Widget build(BuildContext context) {
    return _DetailCard(
      title: 'Notes',
      children: [
        Text(notes, style: AppTextStyles.bodyMedium),
      ],
    );
  }
}

class _LinksCard extends StatelessWidget {
  final JobModel job;

  const _LinksCard({required this.job});

  @override
  Widget build(BuildContext context) {
    return _DetailCard(
      title: 'Links',
      children: [
        if (job.applicationLink != null)
          _LinkRow(
            icon: Icons.link_rounded,
            label: 'Apply Link',
            url: job.applicationLink!,
          ),
        if (job.companyWebsite != null)
          _LinkRow(
            icon: Icons.language_rounded,
            label: 'Company Website',
            url: job.companyWebsite!,
          ),
      ],
    );
  }
}

class _DetailCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _DetailCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTextStyles.titleLarge),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 4),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.grey400),
          const SizedBox(width: 12),
          Text(
            '$label:',
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.grey500),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.bodyMedium.copyWith(color: valueColor),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String url;

  const _LinkRow({required this.icon, required this.label, required this.url});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.primary),
      title: Text(label, style: AppTextStyles.bodyMedium),
      subtitle: Text(
        url,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.bodySmall.copyWith(color: AppColors.primary),
      ),
      onTap: () => launchUrl(Uri.parse(url)),
    );
  }
}
