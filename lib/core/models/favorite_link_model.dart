import 'package:hive/hive.dart';

part 'favorite_link_model.g.dart';

@HiveType(typeId: 9)
class FavoriteLinkModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String userId;

  @HiveField(2)
  late String title;

  @HiveField(3)
  late String url;

  @HiveField(4)
  String? category;

  @HiveField(5)
  String? notes;

  @HiveField(6)
  bool isFavorite;

  @HiveField(7)
  late DateTime createdAt;

  @HiveField(8)
  late DateTime updatedAt;

  @HiveField(9)
  bool isSynced;

  @HiveField(10)
  String? supabaseId;

  @HiveField(11)
  bool isDeleted;

  FavoriteLinkModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.url,
    this.category,
    this.notes,
    this.isFavorite = true,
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
        'url': url,
        'category': category,
        'notes': notes,
        'is_favorite': isFavorite,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'is_deleted': isDeleted,
      };

  factory FavoriteLinkModel.fromJson(Map<String, dynamic> json) =>
      FavoriteLinkModel(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        title: json['title'] as String,
        url: json['url'] as String,
        category: json['category'] as String?,
        notes: json['notes'] as String?,
        isFavorite: json['is_favorite'] as bool? ?? true,
        createdAt: DateTime.parse(json['created_at'] as String),
        updatedAt: DateTime.parse(json['updated_at'] as String),
        isSynced: true,
        supabaseId: json['id'] as String?,
        isDeleted: json['is_deleted'] as bool? ?? false,
      );
}
