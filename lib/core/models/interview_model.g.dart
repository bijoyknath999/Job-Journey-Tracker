// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'interview_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class InterviewModelAdapter extends TypeAdapter<InterviewModel> {
  @override
  final int typeId = 4;

  @override
  InterviewModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return InterviewModel(
      id: fields[0] as String,
      userId: fields[1] as String,
      company: fields[2] as String,
      interviewDate: fields[3] as DateTime?,
      interviewTime: fields[4] as String?,
      location: fields[5] as String?,
      meetingLink: fields[6] as String?,
      contactPerson: fields[7] as String?,
      notes: fields[8] as String?,
      result: fields[9] as String?,
      status: fields[10] as InterviewStatus,
      jobId: fields[11] as String?,
      createdAt: fields[12] as DateTime,
      updatedAt: fields[13] as DateTime,
      isSynced: fields[14] as bool,
      supabaseId: fields[15] as String?,
      isDeleted: fields[16] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, InterviewModel obj) {
    writer
      ..writeByte(17)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.company)
      ..writeByte(3)
      ..write(obj.interviewDate)
      ..writeByte(4)
      ..write(obj.interviewTime)
      ..writeByte(5)
      ..write(obj.location)
      ..writeByte(6)
      ..write(obj.meetingLink)
      ..writeByte(7)
      ..write(obj.contactPerson)
      ..writeByte(8)
      ..write(obj.notes)
      ..writeByte(9)
      ..write(obj.result)
      ..writeByte(10)
      ..write(obj.status)
      ..writeByte(11)
      ..write(obj.jobId)
      ..writeByte(12)
      ..write(obj.createdAt)
      ..writeByte(13)
      ..write(obj.updatedAt)
      ..writeByte(14)
      ..write(obj.isSynced)
      ..writeByte(15)
      ..write(obj.supabaseId)
      ..writeByte(16)
      ..write(obj.isDeleted);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InterviewModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
