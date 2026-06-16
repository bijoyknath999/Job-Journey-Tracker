import 'package:hive/hive.dart';
import 'enums.dart';

part 'interview_model.g.dart';

@HiveType(typeId: 4)
class InterviewModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String userId;

  @HiveField(2)
  late String company;

  @HiveField(3)
  DateTime? interviewDate;

  @HiveField(4)
  String? interviewTime;

  @HiveField(5)
  String? location;

  @HiveField(6)
  String? meetingLink;

  @HiveField(7)
  String? contactPerson;

  @HiveField(8)
  String? notes;

  @HiveField(9)
  String? result;

  @HiveField(10)
  InterviewStatus status;

  @HiveField(11)
  String? jobId;

  @HiveField(12)
  late DateTime createdAt;

  @HiveField(13)
  late DateTime updatedAt;

  @HiveField(14)
  bool isSynced;

  @HiveField(15)
  String? supabaseId;

  @HiveField(16)
  bool isDeleted;

  InterviewModel({
    required this.id,
    required this.userId,
    required this.company,
    this.interviewDate,
    this.interviewTime,
    this.location,
    this.meetingLink,
    this.contactPerson,
    this.notes,
    this.result,
    this.status = InterviewStatus.scheduled,
    this.jobId,
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = false,
    this.supabaseId,
    this.isDeleted = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'company': company,
        'interview_date': interviewDate?.toIso8601String(),
        'interview_time': interviewTime,
        'location': location,
        'meeting_link': meetingLink,
        'contact_person': contactPerson,
        'notes': notes,
        'result': result,
        'status': status.name,
        'job_id': jobId,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'is_deleted': isDeleted,
      };

  factory InterviewModel.fromJson(Map<String, dynamic> json) => InterviewModel(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        company: json['company'] as String,
        interviewDate: json['interview_date'] != null
            ? DateTime.parse(json['interview_date'] as String)
            : null,
        interviewTime: json['interview_time'] as String?,
        location: json['location'] as String?,
        meetingLink: json['meeting_link'] as String?,
        contactPerson: json['contact_person'] as String?,
        notes: json['notes'] as String?,
        result: json['result'] as String?,
        status: InterviewStatus.values.byName(json['status'] as String? ?? 'scheduled'),
        jobId: json['job_id'] as String?,
        createdAt: DateTime.parse(json['created_at'] as String),
        updatedAt: DateTime.parse(json['updated_at'] as String),
        isSynced: true,
        supabaseId: json['id'] as String?,
        isDeleted: json['is_deleted'] as bool? ?? false,
      );
}
