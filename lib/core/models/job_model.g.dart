// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class JobModelAdapter extends TypeAdapter<JobModel> {
  @override
  final int typeId = 1;

  @override
  JobModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return JobModel(
      id: fields[0] as String,
      userId: fields[1] as String,
      jobTitle: fields[2] as String,
      companyName: fields[3] as String,
      category: fields[4] as JobCategory,
      companyWebsite: fields[5] as String?,
      applicationLink: fields[6] as String?,
      portalName: fields[7] as String?,
      portalUsernameEncrypted: fields[8] as String?,
      portalPasswordEncrypted: fields[9] as String?,
      trackingNumber: fields[10] as String?,
      applicationId: fields[11] as String?,
      salary: fields[12] as double?,
      location: fields[13] as String?,
      jobType: fields[14] as String?,
      applicationDate: fields[15] as DateTime?,
      deadline: fields[16] as DateTime?,
      notes: fields[17] as String?,
      resumePath: fields[18] as String?,
      coverLetterPath: fields[19] as String?,
      paymentAmount: fields[20] as double?,
      applicationFee: fields[21] as double?,
      applicationStatus: fields[22] as ApplicationStatus,
      paymentStatus: fields[23] as PaymentStatus,
      createdAt: fields[24] as DateTime,
      updatedAt: fields[25] as DateTime,
      isSynced: fields[26] as bool,
      supabaseId: fields[27] as String?,
      isDeleted: fields[28] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, JobModel obj) {
    writer
      ..writeByte(29)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.jobTitle)
      ..writeByte(3)
      ..write(obj.companyName)
      ..writeByte(4)
      ..write(obj.category)
      ..writeByte(5)
      ..write(obj.companyWebsite)
      ..writeByte(6)
      ..write(obj.applicationLink)
      ..writeByte(7)
      ..write(obj.portalName)
      ..writeByte(8)
      ..write(obj.portalUsernameEncrypted)
      ..writeByte(9)
      ..write(obj.portalPasswordEncrypted)
      ..writeByte(10)
      ..write(obj.trackingNumber)
      ..writeByte(11)
      ..write(obj.applicationId)
      ..writeByte(12)
      ..write(obj.salary)
      ..writeByte(13)
      ..write(obj.location)
      ..writeByte(14)
      ..write(obj.jobType)
      ..writeByte(15)
      ..write(obj.applicationDate)
      ..writeByte(16)
      ..write(obj.deadline)
      ..writeByte(17)
      ..write(obj.notes)
      ..writeByte(18)
      ..write(obj.resumePath)
      ..writeByte(19)
      ..write(obj.coverLetterPath)
      ..writeByte(20)
      ..write(obj.paymentAmount)
      ..writeByte(21)
      ..write(obj.applicationFee)
      ..writeByte(22)
      ..write(obj.applicationStatus)
      ..writeByte(23)
      ..write(obj.paymentStatus)
      ..writeByte(24)
      ..write(obj.createdAt)
      ..writeByte(25)
      ..write(obj.updatedAt)
      ..writeByte(26)
      ..write(obj.isSynced)
      ..writeByte(27)
      ..write(obj.supabaseId)
      ..writeByte(28)
      ..write(obj.isDeleted);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JobModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
