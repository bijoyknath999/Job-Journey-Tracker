// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SettingsModelAdapter extends TypeAdapter<SettingsModel> {
  @override
  final int typeId = 6;

  @override
  SettingsModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SettingsModel(
      themeMode: fields[0] as String,
      language: fields[1] as String,
      syncMode: fields[2] as SyncMode,
      notificationsEnabled: fields[3] as bool,
      motivationMorningEnabled: fields[4] as bool,
      motivationMorningTime: fields[5] as String,
      motivationEveningEnabled: fields[6] as bool,
      motivationEveningTime: fields[7] as String,
      deadlineRemindersEnabled: fields[8] as bool,
      syncIntervalMinutes: fields[9] as int,
      autoSync: fields[10] as bool,
      documentStorageMode: fields[11] as DocumentStorageMode,
      updatedAt: fields[12] as DateTime,
      dashboardColorIndex: fields[13] as int? ?? 0,
      dashboardTemplateIndex: fields[14] as int? ?? 0,
    );
  }

  @override
  void write(BinaryWriter writer, SettingsModel obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.themeMode)
      ..writeByte(1)
      ..write(obj.language)
      ..writeByte(2)
      ..write(obj.syncMode)
      ..writeByte(3)
      ..write(obj.notificationsEnabled)
      ..writeByte(4)
      ..write(obj.motivationMorningEnabled)
      ..writeByte(5)
      ..write(obj.motivationMorningTime)
      ..writeByte(6)
      ..write(obj.motivationEveningEnabled)
      ..writeByte(7)
      ..write(obj.motivationEveningTime)
      ..writeByte(8)
      ..write(obj.deadlineRemindersEnabled)
      ..writeByte(9)
      ..write(obj.syncIntervalMinutes)
      ..writeByte(10)
      ..write(obj.autoSync)
      ..writeByte(11)
      ..write(obj.documentStorageMode)
      ..writeByte(12)
      ..write(obj.updatedAt)
      ..writeByte(13)
      ..write(obj.dashboardColorIndex)
      ..writeByte(14)
      ..write(obj.dashboardTemplateIndex);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SettingsModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
