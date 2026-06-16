// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_queue_item_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SyncQueueItemModelAdapter extends TypeAdapter<SyncQueueItemModel> {
  @override
  final int typeId = 10;

  @override
  SyncQueueItemModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SyncQueueItemModel(
      id: fields[0] as String,
      tableName: fields[1] as String,
      recordId: fields[2] as String,
      operation: fields[3] as String,
      dataJson: fields[4] as String,
      createdAt: fields[5] as DateTime,
      retryCount: fields[6] as int,
      errorMessage: fields[7] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, SyncQueueItemModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.tableName)
      ..writeByte(2)
      ..write(obj.recordId)
      ..writeByte(3)
      ..write(obj.operation)
      ..writeByte(4)
      ..write(obj.dataJson)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.retryCount)
      ..writeByte(7)
      ..write(obj.errorMessage);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SyncQueueItemModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
