import 'package:hive/hive.dart';
import 'enums.dart';

part 'exam_model.g.dart';

@HiveType(typeId: 3)
class ExamModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String userId;

  @HiveField(2)
  late String examName;

  @HiveField(3)
  late String company;

  @HiveField(4)
  ExamType examType;

  @HiveField(5)
  DateTime? examDate;

  @HiveField(6)
  String? examTime;

  @HiveField(7)
  String? location;

  @HiveField(8)
  String? notes;

  @HiveField(9)
  String? jobId;

  @HiveField(10)
  late DateTime createdAt;

  @HiveField(11)
  late DateTime updatedAt;

  @HiveField(12)
  bool isSynced;

  @HiveField(13)
  String? supabaseId;

  @HiveField(14)
  bool isDeleted;

  ExamModel({
    required this.id,
    required this.userId,
    required this.examName,
    required this.company,
    this.examType = ExamType.written,
    this.examDate,
    this.examTime,
    this.location,
    this.notes,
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
        'exam_name': examName,
        'company': company,
        'exam_type': examType.name,
        'exam_date': examDate?.toIso8601String(),
        'exam_time': examTime,
        'location': location,
        'notes': notes,
        'job_id': jobId,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'is_deleted': isDeleted,
      };

  factory ExamModel.fromJson(Map<String, dynamic> json) => ExamModel(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        examName: json['exam_name'] as String,
        company: json['company'] as String,
        examType: ExamType.values.byName(json['exam_type'] as String? ?? 'written'),
        examDate: json['exam_date'] != null
            ? DateTime.parse(json['exam_date'] as String)
            : null,
        examTime: json['exam_time'] as String?,
        location: json['location'] as String?,
        notes: json['notes'] as String?,
        jobId: json['job_id'] as String?,
        createdAt: DateTime.parse(json['created_at'] as String),
        updatedAt: DateTime.parse(json['updated_at'] as String),
        isSynced: true,
        supabaseId: json['id'] as String?,
        isDeleted: json['is_deleted'] as bool? ?? false,
      );
}
