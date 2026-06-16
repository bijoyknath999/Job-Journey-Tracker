import 'package:hive/hive.dart';
import 'enums.dart';

part 'document_model.g.dart';

@HiveType(typeId: 2)
class DocumentModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String userId;

  @HiveField(2)
  late String fileName;

  @HiveField(3)
  DocumentType documentType;

  @HiveField(4)
  late String localPath;

  @HiveField(5)
  String? cloudUrl;

  @HiveField(6)
  DocumentStorageMode storageMode;

  @HiveField(7)
  late int fileSizeBytes;

  @HiveField(8)
  String? jobId;

  @HiveField(9)
  String? notes;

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

  DocumentModel({
    required this.id,
    required this.userId,
    required this.fileName,
    this.documentType = DocumentType.resume,
    required this.localPath,
    this.cloudUrl,
    this.storageMode = DocumentStorageMode.localAndCloud,
    required this.fileSizeBytes,
    this.jobId,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = false,
    this.supabaseId,
    this.isDeleted = false,
  });

  double get fileSizeMB => fileSizeBytes / (1024 * 1024);

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'file_name': fileName,
        'document_type': documentType.name,
        'cloud_url': cloudUrl,
        'storage_mode': storageMode.name,
        'file_size_bytes': fileSizeBytes,
        'job_id': jobId,
        'notes': notes,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'is_deleted': isDeleted,
      };
}
