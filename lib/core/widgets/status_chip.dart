import 'package:flutter/material.dart';
import '../models/enums.dart';
import '../theme/app_colors.dart';

class StatusChip extends StatelessWidget {
  final ApplicationStatus status;
  final double fontSize;

  const StatusChip({super.key, required this.status, this.fontSize = 11});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: _color,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color get _color {
    switch (status) {
      case ApplicationStatus.draft:
        return AppColors.statusDraft;
      case ApplicationStatus.applied:
        return AppColors.statusApplied;
      case ApplicationStatus.underReview:
        return AppColors.statusUnderReview;
      case ApplicationStatus.exam:
        return AppColors.statusExam;
      case ApplicationStatus.interview:
        return AppColors.statusInterview;
      case ApplicationStatus.selected:
        return AppColors.statusSelected;
      case ApplicationStatus.rejected:
        return AppColors.statusRejected;
      case ApplicationStatus.cancelled:
        return AppColors.statusCancelled;
    }
  }
}

class PaymentChip extends StatelessWidget {
  final PaymentStatus status;
  final double fontSize;

  const PaymentChip({super.key, required this.status, this.fontSize = 11});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: _color,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color get _color {
    switch (status) {
      case PaymentStatus.notRequired:
        return AppColors.paymentNotRequired;
      case PaymentStatus.unpaid:
        return AppColors.paymentUnpaid;
      case PaymentStatus.paid:
        return AppColors.paymentPaid;
      case PaymentStatus.refunded:
        return AppColors.paymentRefunded;
    }
  }
}

class PriorityChip extends StatelessWidget {
  final ReminderPriority priority;
  final double fontSize;

  const PriorityChip({super.key, required this.priority, this.fontSize = 11});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        priority.label,
        style: TextStyle(
          color: _color,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color get _color {
    switch (priority) {
      case ReminderPriority.low:
        return AppColors.priorityLow;
      case ReminderPriority.medium:
        return AppColors.priorityMedium;
      case ReminderPriority.high:
        return AppColors.priorityHigh;
      case ReminderPriority.critical:
        return AppColors.priorityCritical;
    }
  }
}
