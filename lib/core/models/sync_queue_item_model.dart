import 'package:hive/hive.dart';

part 'sync_queue_item_model.g.dart';

@HiveType(typeId: 10)
class SyncQueueItemModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String tableName;

  @HiveField(2)
  late String recordId;

  @HiveField(3)
  late String operation; // 'create', 'update', 'delete'

  @HiveField(4)
  late String dataJson;

  @HiveField(5)
  late DateTime createdAt;

  @HiveField(6)
  int retryCount;

  @HiveField(7)
  String? errorMessage;

  SyncQueueItemModel({
    required this.id,
    required this.tableName,
    required this.recordId,
    required this.operation,
    required this.dataJson,
    required this.createdAt,
    this.retryCount = 0,
    this.errorMessage,
  });
}
