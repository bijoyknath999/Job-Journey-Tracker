import 'package:hive/hive.dart';

part 'enums.g.dart';

@HiveType(typeId: 20)
enum ApplicationStatus {
  @HiveField(0)
  draft,
  @HiveField(1)
  applied,
  @HiveField(2)
  underReview,
  @HiveField(3)
  exam,
  @HiveField(4)
  interview,
  @HiveField(5)
  selected,
  @HiveField(6)
  rejected,
  @HiveField(7)
  cancelled,
}

extension ApplicationStatusExt on ApplicationStatus {
  String get label {
    switch (this) {
      case ApplicationStatus.draft:
        return 'Draft';
      case ApplicationStatus.applied:
        return 'Applied';
      case ApplicationStatus.underReview:
        return 'Under Review';
      case ApplicationStatus.exam:
        return 'Exam';
      case ApplicationStatus.interview:
        return 'Interview';
      case ApplicationStatus.selected:
        return 'Selected';
      case ApplicationStatus.rejected:
        return 'Rejected';
      case ApplicationStatus.cancelled:
        return 'Cancelled';
    }
  }

  static ApplicationStatus fromLabel(String label) {
    return ApplicationStatus.values.firstWhere(
      (e) => e.label.toLowerCase() == label.toLowerCase(),
      orElse: () => ApplicationStatus.draft,
    );
  }
}

@HiveType(typeId: 21)
enum PaymentStatus {
  @HiveField(0)
  notRequired,
  @HiveField(1)
  unpaid,
  @HiveField(2)
  paid,
  @HiveField(3)
  refunded,
}

extension PaymentStatusExt on PaymentStatus {
  String get label {
    switch (this) {
      case PaymentStatus.notRequired:
        return 'Not Required';
      case PaymentStatus.unpaid:
        return 'Unpaid';
      case PaymentStatus.paid:
        return 'Paid';
      case PaymentStatus.refunded:
        return 'Refunded';
    }
  }
}

@HiveType(typeId: 22)
enum JobCategory {
  @HiveField(0)
  government,
  @HiveField(1)
  bank,
  @HiveField(2)
  privateCompany,
  @HiveField(3)
  it,
  @HiveField(4)
  software,
  @HiveField(5)
  engineering,
  @HiveField(6)
  healthcare,
  @HiveField(7)
  teaching,
  @HiveField(8)
  ngo,
  @HiveField(9)
  remote,
  @HiveField(10)
  freelance,
  @HiveField(11)
  internship,
  @HiveField(12)
  others,
}

extension JobCategoryExt on JobCategory {
  String get label {
    switch (this) {
      case JobCategory.government:
        return 'Government';
      case JobCategory.bank:
        return 'Bank';
      case JobCategory.privateCompany:
        return 'Private Company';
      case JobCategory.it:
        return 'IT';
      case JobCategory.software:
        return 'Software';
      case JobCategory.engineering:
        return 'Engineering';
      case JobCategory.healthcare:
        return 'Healthcare';
      case JobCategory.teaching:
        return 'Teaching';
      case JobCategory.ngo:
        return 'NGO';
      case JobCategory.remote:
        return 'Remote';
      case JobCategory.freelance:
        return 'Freelance';
      case JobCategory.internship:
        return 'Internship';
      case JobCategory.others:
        return 'Others';
    }
  }
}

@HiveType(typeId: 23)
enum ExamType {
  @HiveField(0)
  written,
  @HiveField(1)
  mcq,
  @HiveField(2)
  online,
  @HiveField(3)
  practical,
  @HiveField(4)
  viva,
  @HiveField(5)
  interview,
}

extension ExamTypeExt on ExamType {
  String get label {
    switch (this) {
      case ExamType.written:
        return 'Written';
      case ExamType.mcq:
        return 'MCQ';
      case ExamType.online:
        return 'Online';
      case ExamType.practical:
        return 'Practical';
      case ExamType.viva:
        return 'Viva';
      case ExamType.interview:
        return 'Interview';
    }
  }
}

@HiveType(typeId: 24)
enum InterviewStatus {
  @HiveField(0)
  scheduled,
  @HiveField(1)
  completed,
  @HiveField(2)
  selected,
  @HiveField(3)
  rejected,
  @HiveField(4)
  rescheduled,
  @HiveField(5)
  cancelled,
}

extension InterviewStatusExt on InterviewStatus {
  String get label {
    switch (this) {
      case InterviewStatus.scheduled:
        return 'Scheduled';
      case InterviewStatus.completed:
        return 'Completed';
      case InterviewStatus.selected:
        return 'Selected';
      case InterviewStatus.rejected:
        return 'Rejected';
      case InterviewStatus.rescheduled:
        return 'Rescheduled';
      case InterviewStatus.cancelled:
        return 'Cancelled';
    }
  }
}

@HiveType(typeId: 25)
enum ReminderType {
  @HiveField(0)
  oneTime,
  @HiveField(1)
  daily,
  @HiveField(2)
  weekly,
  @HiveField(3)
  monthly,
  @HiveField(4)
  custom,
}

extension ReminderTypeExt on ReminderType {
  String get label {
    switch (this) {
      case ReminderType.oneTime:
        return 'One Time';
      case ReminderType.daily:
        return 'Daily';
      case ReminderType.weekly:
        return 'Weekly';
      case ReminderType.monthly:
        return 'Monthly';
      case ReminderType.custom:
        return 'Custom';
    }
  }
}

@HiveType(typeId: 26)
enum ReminderPriority {
  @HiveField(0)
  low,
  @HiveField(1)
  medium,
  @HiveField(2)
  high,
  @HiveField(3)
  critical,
}

extension ReminderPriorityExt on ReminderPriority {
  String get label {
    switch (this) {
      case ReminderPriority.low:
        return 'Low';
      case ReminderPriority.medium:
        return 'Medium';
      case ReminderPriority.high:
        return 'High';
      case ReminderPriority.critical:
        return 'Critical';
    }
  }
}

@HiveType(typeId: 27)
enum SyncMode {
  @HiveField(0)
  offlineOnly,
  @HiveField(1)
  cloudOnly,
  @HiveField(2)
  smartSync,
}

extension SyncModeExt on SyncMode {
  String get label {
    switch (this) {
      case SyncMode.offlineOnly:
        return 'Offline Only';
      case SyncMode.cloudOnly:
        return 'Cloud Only';
      case SyncMode.smartSync:
        return 'Smart Sync';
    }
  }

  String get description {
    switch (this) {
      case SyncMode.offlineOnly:
        return 'Store everything locally. No cloud sync.';
      case SyncMode.cloudOnly:
        return 'Store everything in the cloud.';
      case SyncMode.smartSync:
        return 'Store locally first, sync automatically when online.';
    }
  }
}

@HiveType(typeId: 28)
enum DocumentType {
  @HiveField(0)
  resume,
  @HiveField(1)
  cv,
  @HiveField(2)
  coverLetter,
  @HiveField(3)
  certificate,
  @HiveField(4)
  other,
}

extension DocumentTypeExt on DocumentType {
  String get label {
    switch (this) {
      case DocumentType.resume:
        return 'Resume';
      case DocumentType.cv:
        return 'CV';
      case DocumentType.coverLetter:
        return 'Cover Letter';
      case DocumentType.certificate:
        return 'Certificate';
      case DocumentType.other:
        return 'Other';
    }
  }
}

@HiveType(typeId: 29)
enum DocumentStorageMode {
  @HiveField(0)
  localOnly,
  @HiveField(1)
  cloudOnly,
  @HiveField(2)
  localAndCloud,
}

extension DocumentStorageModeExt on DocumentStorageMode {
  String get label {
    switch (this) {
      case DocumentStorageMode.localOnly:
        return 'Local Only';
      case DocumentStorageMode.cloudOnly:
        return 'Cloud Only';
      case DocumentStorageMode.localAndCloud:
        return 'Local + Cloud';
    }
  }
}

enum AppThemeMode { light, dark, system }

enum NotificationType {
  reminder,
  examReminder,
  interviewReminder,
  deadlineReminder,
  paymentReminder,
  motivationReminder,
  followUpReminder,
}
