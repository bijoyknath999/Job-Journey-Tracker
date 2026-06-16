// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'enums.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ApplicationStatusAdapter extends TypeAdapter<ApplicationStatus> {
  @override
  final int typeId = 20;

  @override
  ApplicationStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ApplicationStatus.draft;
      case 1:
        return ApplicationStatus.applied;
      case 2:
        return ApplicationStatus.underReview;
      case 3:
        return ApplicationStatus.exam;
      case 4:
        return ApplicationStatus.interview;
      case 5:
        return ApplicationStatus.selected;
      case 6:
        return ApplicationStatus.rejected;
      case 7:
        return ApplicationStatus.cancelled;
      default:
        return ApplicationStatus.draft;
    }
  }

  @override
  void write(BinaryWriter writer, ApplicationStatus obj) {
    writer.writeByte(obj.index);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ApplicationStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PaymentStatusAdapter extends TypeAdapter<PaymentStatus> {
  @override
  final int typeId = 21;

  @override
  PaymentStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return PaymentStatus.notRequired;
      case 1:
        return PaymentStatus.unpaid;
      case 2:
        return PaymentStatus.paid;
      case 3:
        return PaymentStatus.refunded;
      default:
        return PaymentStatus.notRequired;
    }
  }

  @override
  void write(BinaryWriter writer, PaymentStatus obj) {
    writer.writeByte(obj.index);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaymentStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class JobCategoryAdapter extends TypeAdapter<JobCategory> {
  @override
  final int typeId = 22;

  @override
  JobCategory read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return JobCategory.government;
      case 1:
        return JobCategory.bank;
      case 2:
        return JobCategory.privateCompany;
      case 3:
        return JobCategory.it;
      case 4:
        return JobCategory.software;
      case 5:
        return JobCategory.engineering;
      case 6:
        return JobCategory.healthcare;
      case 7:
        return JobCategory.teaching;
      case 8:
        return JobCategory.ngo;
      case 9:
        return JobCategory.remote;
      case 10:
        return JobCategory.freelance;
      case 11:
        return JobCategory.internship;
      case 12:
        return JobCategory.others;
      default:
        return JobCategory.others;
    }
  }

  @override
  void write(BinaryWriter writer, JobCategory obj) {
    writer.writeByte(obj.index);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JobCategoryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ExamTypeAdapter extends TypeAdapter<ExamType> {
  @override
  final int typeId = 23;

  @override
  ExamType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ExamType.written;
      case 1:
        return ExamType.mcq;
      case 2:
        return ExamType.online;
      case 3:
        return ExamType.practical;
      case 4:
        return ExamType.viva;
      case 5:
        return ExamType.interview;
      default:
        return ExamType.written;
    }
  }

  @override
  void write(BinaryWriter writer, ExamType obj) {
    writer.writeByte(obj.index);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExamTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class InterviewStatusAdapter extends TypeAdapter<InterviewStatus> {
  @override
  final int typeId = 24;

  @override
  InterviewStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return InterviewStatus.scheduled;
      case 1:
        return InterviewStatus.completed;
      case 2:
        return InterviewStatus.selected;
      case 3:
        return InterviewStatus.rejected;
      case 4:
        return InterviewStatus.rescheduled;
      case 5:
        return InterviewStatus.cancelled;
      default:
        return InterviewStatus.scheduled;
    }
  }

  @override
  void write(BinaryWriter writer, InterviewStatus obj) {
    writer.writeByte(obj.index);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InterviewStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ReminderTypeAdapter extends TypeAdapter<ReminderType> {
  @override
  final int typeId = 25;

  @override
  ReminderType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ReminderType.oneTime;
      case 1:
        return ReminderType.daily;
      case 2:
        return ReminderType.weekly;
      case 3:
        return ReminderType.monthly;
      case 4:
        return ReminderType.custom;
      default:
        return ReminderType.oneTime;
    }
  }

  @override
  void write(BinaryWriter writer, ReminderType obj) {
    writer.writeByte(obj.index);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReminderTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ReminderPriorityAdapter extends TypeAdapter<ReminderPriority> {
  @override
  final int typeId = 26;

  @override
  ReminderPriority read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ReminderPriority.low;
      case 1:
        return ReminderPriority.medium;
      case 2:
        return ReminderPriority.high;
      case 3:
        return ReminderPriority.critical;
      default:
        return ReminderPriority.low;
    }
  }

  @override
  void write(BinaryWriter writer, ReminderPriority obj) {
    writer.writeByte(obj.index);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReminderPriorityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class SyncModeAdapter extends TypeAdapter<SyncMode> {
  @override
  final int typeId = 27;

  @override
  SyncMode read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return SyncMode.offlineOnly;
      case 1:
        return SyncMode.cloudOnly;
      case 2:
        return SyncMode.smartSync;
      default:
        return SyncMode.smartSync;
    }
  }

  @override
  void write(BinaryWriter writer, SyncMode obj) {
    writer.writeByte(obj.index);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SyncModeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class DocumentTypeAdapter extends TypeAdapter<DocumentType> {
  @override
  final int typeId = 28;

  @override
  DocumentType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return DocumentType.resume;
      case 1:
        return DocumentType.cv;
      case 2:
        return DocumentType.coverLetter;
      case 3:
        return DocumentType.certificate;
      case 4:
        return DocumentType.other;
      default:
        return DocumentType.other;
    }
  }

  @override
  void write(BinaryWriter writer, DocumentType obj) {
    writer.writeByte(obj.index);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DocumentTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class DocumentStorageModeAdapter extends TypeAdapter<DocumentStorageMode> {
  @override
  final int typeId = 29;

  @override
  DocumentStorageMode read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return DocumentStorageMode.localOnly;
      case 1:
        return DocumentStorageMode.cloudOnly;
      case 2:
        return DocumentStorageMode.localAndCloud;
      default:
        return DocumentStorageMode.localAndCloud;
    }
  }

  @override
  void write(BinaryWriter writer, DocumentStorageMode obj) {
    writer.writeByte(obj.index);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DocumentStorageModeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
