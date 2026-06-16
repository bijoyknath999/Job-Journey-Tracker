import 'package:hive/hive.dart';
import 'enums.dart';

part 'reminder_model.g.dart';

@HiveType(typeId: 5)
class ReminderModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String userId;

  @HiveField(2)
  late String title;

  @HiveField(3)
  String? description;

  @HiveField(4)
  DateTime? reminderDate;

  @HiveField(5)
  String? reminderTime;

  @HiveField(6)
  ReminderType reminderType;

  @HiveField(7)
  ReminderPriority priority;

  @HiveField(8)
  String? applyLink;

  @HiveField(9)
  String? notes;

  @HiveField(10)
  bool isActive;

  @HiveField(11)
  int? notificationId;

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

  ReminderModel({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    this.reminderDate,
    this.reminderTime,
    this.reminderType = ReminderType.oneTime,
    this.priority = ReminderPriority.medium,
    this.applyLink,
    this.notes,
    this.isActive = true,
    this.notificationId,
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = false,
    this.supabaseId,
    this.isDeleted = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'title': title,
        'description': description,
        'reminder_date': reminderDate?.toIso8601String(),
        'reminder_time': reminderTime,
        'reminder_type': reminderType.name,
        'priority': priority.name,
        'apply_link': applyLink,
        'notes': notes,
        'is_active': isActive,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'is_deleted': isDeleted,
      };

  factory ReminderModel.fromJson(Map<String, dynamic> json) => ReminderModel(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        title: json['title'] as String,
        description: json['description'] as String?,
        reminderDate: json['reminder_date'] != null
            ? DateTime.parse(json['reminder_date'] as String)
            : null,
        reminderTime: json['reminder_time'] as String?,
        reminderType: ReminderType.values.byName(
          json['reminder_type'] as String? ?? 'oneTime',
        ),
        priority: ReminderPriority.values.byName(
          json['priority'] as String? ?? 'medium',
        ),
        applyLink: json['apply_link'] as String?,
        notes: json['notes'] as String?,
        isActive: json['is_active'] as bool? ?? true,
        createdAt: DateTime.parse(json['created_at'] as String),
        updatedAt: DateTime.parse(json['updated_at'] as String),
        isSynced: true,
        supabaseId: json['id'] as String?,
        isDeleted: json['is_deleted'] as bool? ?? false,
      );
}
