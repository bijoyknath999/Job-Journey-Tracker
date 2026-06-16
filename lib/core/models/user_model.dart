import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class UserModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String email;

  @HiveField(2)
  String? fullName;

  @HiveField(3)
  String? careerGoal;

  @HiveField(4)
  String? preferredJobCategory;

  @HiveField(5)
  String? avatarUrl;

  @HiveField(6)
  late DateTime memberSince;

  @HiveField(7)
  late DateTime updatedAt;

  UserModel({
    required this.id,
    required this.email,
    this.fullName,
    this.careerGoal,
    this.preferredJobCategory,
    this.avatarUrl,
    required this.memberSince,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'full_name': fullName,
        'career_goal': careerGoal,
        'preferred_job_category': preferredJobCategory,
        'avatar_url': avatarUrl,
        'member_since': memberSince.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        email: json['email'] as String,
        fullName: json['full_name'] as String?,
        careerGoal: json['career_goal'] as String?,
        preferredJobCategory: json['preferred_job_category'] as String?,
        avatarUrl: json['avatar_url'] as String?,
        memberSince: json['member_since'] != null
            ? DateTime.parse(json['member_since'] as String)
            : DateTime.now(),
        updatedAt: json['updated_at'] != null
            ? DateTime.parse(json['updated_at'] as String)
            : DateTime.now(),
      );
}
