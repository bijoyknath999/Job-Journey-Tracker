// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exam_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ExamModelAdapter extends TypeAdapter<ExamModel> {
  @override
  final int typeId = 3;

  @override
  ExamModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ExamModel(
      id: fields[0] as String,
      userId: fields[1] as String,
      examName: fields[2] as String,
      company: fields[3] as String,
      examType: fields[4] as ExamType,
      examDate: fields[5] as DateTime?,
      examTime: fields[6] as String?,
      location: fields[7] as String?,
      notes: fields[8] as String?,
      jobId: fields[9] as String?,
      createdAt: fields[10] as DateTime,
      updatedAt: fields[11] as DateTime,
      isSynced: fields[12] as bool,
      supabaseId: fields[13] as String?,
      isDeleted: fields[14] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, ExamModel obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.examName)
      ..writeByte(3)
      ..write(obj.company)
      ..writeByte(4)
      ..write(obj.examType)
      ..writeByte(5)
      ..write(obj.examDate)
      ..writeByte(6)
      ..write(obj.examTime)
      ..writeByte(7)
      ..write(obj.location)
      ..writeByte(8)
      ..write(obj.notes)
      ..writeByte(9)
      ..write(obj.jobId)
      ..writeByte(10)
      ..write(obj.createdAt)
      ..writeByte(11)
      ..write(obj.updatedAt)
      ..writeByte(12)
      ..write(obj.isSynced)
      ..writeByte(13)
      ..write(obj.supabaseId)
      ..writeByte(14)
      ..write(obj.isDeleted);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExamModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
