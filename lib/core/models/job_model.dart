import 'package:hive/hive.dart';
import 'enums.dart';

part 'job_model.g.dart';

@HiveType(typeId: 1)
class JobModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String userId;

  @HiveField(2)
  late String jobTitle;

  @HiveField(3)
  late String companyName;

  @HiveField(4)
  JobCategory category;

  @HiveField(5)
  String? companyWebsite;

  @HiveField(6)
  String? applicationLink;

  @HiveField(7)
  String? portalName;

  @HiveField(8)
  String? portalUsernameEncrypted;

  @HiveField(9)
  String? portalPasswordEncrypted;

  @HiveField(10)
  String? trackingNumber;

  @HiveField(11)
  String? applicationId;

  @HiveField(12)
  double? salary;

  @HiveField(13)
  String? location;

  @HiveField(14)
  String? jobType;

  @HiveField(15)
  DateTime? applicationDate;

  @HiveField(16)
  DateTime? deadline;

  @HiveField(17)
  String? notes;

  @HiveField(18)
  String? resumePath;

  @HiveField(19)
  String? coverLetterPath;

  @HiveField(20)
  double? paymentAmount;

  @HiveField(21)
  double? applicationFee;

  @HiveField(22)
  ApplicationStatus applicationStatus;

  @HiveField(23)
  PaymentStatus paymentStatus;

  @HiveField(24)
  late DateTime createdAt;

  @HiveField(25)
  late DateTime updatedAt;

  @HiveField(26)
  bool isSynced;

  @HiveField(27)
  String? supabaseId;

  @HiveField(28)
  bool isDeleted;

  JobModel({
    required this.id,
    required this.userId,
    required this.jobTitle,
    required this.companyName,
    this.category = JobCategory.others,
    this.companyWebsite,
    this.applicationLink,
    this.portalName,
    this.portalUsernameEncrypted,
    this.portalPasswordEncrypted,
    this.trackingNumber,
    this.applicationId,
    this.salary,
    this.location,
    this.jobType,
    this.applicationDate,
    this.deadline,
    this.notes,
    this.resumePath,
    this.coverLetterPath,
    this.paymentAmount,
    this.applicationFee,
    this.applicationStatus = ApplicationStatus.draft,
    this.paymentStatus = PaymentStatus.notRequired,
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = false,
    this.supabaseId,
    this.isDeleted = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'job_title': jobTitle,
        'company_name': companyName,
        'category': category.name,
        'company_website': companyWebsite,
        'application_link': applicationLink,
        'portal_name': portalName,
        'tracking_number': trackingNumber,
        'application_id': applicationId,
        'salary': salary,
        'location': location,
        'job_type': jobType,
        'application_date': applicationDate?.toIso8601String(),
        'deadline': deadline?.toIso8601String(),
        'notes': notes,
        'payment_amount': paymentAmount,
        'application_fee': applicationFee,
        'application_status': applicationStatus.name,
        'payment_status': paymentStatus.name,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'is_deleted': isDeleted,
      };

  factory JobModel.fromJson(Map<String, dynamic> json) => JobModel(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        jobTitle: json['job_title'] as String,
        companyName: json['company_name'] as String,
        category: JobCategory.values.byName(json['category'] as String? ?? 'others'),
        companyWebsite: json['company_website'] as String?,
        applicationLink: json['application_link'] as String?,
        portalName: json['portal_name'] as String?,
        trackingNumber: json['tracking_number'] as String?,
        applicationId: json['application_id'] as String?,
        salary: (json['salary'] as num?)?.toDouble(),
        location: json['location'] as String?,
        jobType: json['job_type'] as String?,
        applicationDate: json['application_date'] != null
            ? DateTime.parse(json['application_date'] as String)
            : null,
        deadline: json['deadline'] != null
            ? DateTime.parse(json['deadline'] as String)
            : null,
        notes: json['notes'] as String?,
        paymentAmount: (json['payment_amount'] as num?)?.toDouble(),
        applicationFee: (json['application_fee'] as num?)?.toDouble(),
        applicationStatus: ApplicationStatus.values.byName(
          json['application_status'] as String? ?? 'draft',
        ),
        paymentStatus: PaymentStatus.values.byName(
          json['payment_status'] as String? ?? 'notRequired',
        ),
        createdAt: DateTime.parse(json['created_at'] as String),
        updatedAt: DateTime.parse(json['updated_at'] as String),
        isSynced: true,
        supabaseId: json['id'] as String?,
        isDeleted: json['is_deleted'] as bool? ?? false,
      );

  JobModel copyWith({
    String? jobTitle,
    String? companyName,
    JobCategory? category,
    String? companyWebsite,
    String? applicationLink,
    String? portalName,
    String? trackingNumber,
    String? applicationId,
    double? salary,
    String? location,
    String? jobType,
    DateTime? applicationDate,
    DateTime? deadline,
    String? notes,
    String? resumePath,
    String? coverLetterPath,
    double? paymentAmount,
    double? applicationFee,
    ApplicationStatus? applicationStatus,
    PaymentStatus? paymentStatus,
  }) =>
      JobModel(
        id: id,
        userId: userId,
        jobTitle: jobTitle ?? this.jobTitle,
        companyName: companyName ?? this.companyName,
        category: category ?? this.category,
        companyWebsite: companyWebsite ?? this.companyWebsite,
        applicationLink: applicationLink ?? this.applicationLink,
        portalName: portalName ?? this.portalName,
        portalUsernameEncrypted: portalUsernameEncrypted,
        portalPasswordEncrypted: portalPasswordEncrypted,
        trackingNumber: trackingNumber ?? this.trackingNumber,
        applicationId: applicationId ?? this.applicationId,
        salary: salary ?? this.salary,
        location: location ?? this.location,
        jobType: jobType ?? this.jobType,
        applicationDate: applicationDate ?? this.applicationDate,
        deadline: deadline ?? this.deadline,
        notes: notes ?? this.notes,
        resumePath: resumePath ?? this.resumePath,
        coverLetterPath: coverLetterPath ?? this.coverLetterPath,
        paymentAmount: paymentAmount ?? this.paymentAmount,
        applicationFee: applicationFee ?? this.applicationFee,
        applicationStatus: applicationStatus ?? this.applicationStatus,
        paymentStatus: paymentStatus ?? this.paymentStatus,
        createdAt: createdAt,
        updatedAt: DateTime.now(),
        isSynced: false,
        supabaseId: supabaseId,
        isDeleted: isDeleted,
      );
}
