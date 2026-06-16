// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorite_link_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FavoriteLinkModelAdapter extends TypeAdapter<FavoriteLinkModel> {
  @override
  final int typeId = 9;

  @override
  FavoriteLinkModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FavoriteLinkModel(
      id: fields[0] as String,
      userId: fields[1] as String,
      title: fields[2] as String,
      url: fields[3] as String,
      category: fields[4] as String?,
      notes: fields[5] as String?,
      isFavorite: fields[6] as bool,
      createdAt: fields[7] as DateTime,
      updatedAt: fields[8] as DateTime,
      isSynced: fields[9] as bool,
      supabaseId: fields[10] as String?,
      isDeleted: fields[11] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, FavoriteLinkModel obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.url)
      ..writeByte(4)
      ..write(obj.category)
      ..writeByte(5)
      ..write(obj.notes)
      ..writeByte(6)
      ..write(obj.isFavorite)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.updatedAt)
      ..writeByte(9)
      ..write(obj.isSynced)
      ..writeByte(10)
      ..write(obj.supabaseId)
      ..writeByte(11)
      ..write(obj.isDeleted);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FavoriteLinkModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
