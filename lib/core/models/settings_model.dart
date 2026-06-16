import 'package:hive/hive.dart';
import 'enums.dart';

part 'settings_model.g.dart';

@HiveType(typeId: 6)
class SettingsModel extends HiveObject {
  @HiveField(0)
  String themeMode;

  @HiveField(1)
  String language;

  @HiveField(2)
  SyncMode syncMode;

  @HiveField(3)
  bool notificationsEnabled;

  @HiveField(4)
  bool motivationMorningEnabled;

  @HiveField(5)
  String motivationMorningTime;

  @HiveField(6)
  bool motivationEveningEnabled;

  @HiveField(7)
  String motivationEveningTime;

  @HiveField(8)
  bool deadlineRemindersEnabled;

  @HiveField(9)
  int syncIntervalMinutes;

  @HiveField(10)
  bool autoSync;

  @HiveField(11)
  DocumentStorageMode documentStorageMode;

  @HiveField(12)
  DateTime updatedAt;

  @HiveField(13)
  int dashboardColorIndex;

  @HiveField(14)
  int dashboardTemplateIndex;

  SettingsModel({
    this.themeMode = 'system',
    this.language = 'en',
    this.syncMode = SyncMode.smartSync,
    this.notificationsEnabled = true,
    this.motivationMorningEnabled = true,
    this.motivationMorningTime = '09:00',
    this.motivationEveningEnabled = true,
    this.motivationEveningTime = '19:00',
    this.deadlineRemindersEnabled = true,
    this.syncIntervalMinutes = 15,
    this.autoSync = true,
    this.documentStorageMode = DocumentStorageMode.localAndCloud,
    DateTime? updatedAt,
    this.dashboardColorIndex = 0,
    this.dashboardTemplateIndex = 0,
  }) : updatedAt = updatedAt ?? DateTime.now();

  SettingsModel copyWith({
    String? themeMode,
    String? language,
    SyncMode? syncMode,
    bool? notificationsEnabled,
    bool? motivationMorningEnabled,
    String? motivationMorningTime,
    bool? motivationEveningEnabled,
    String? motivationEveningTime,
    bool? deadlineRemindersEnabled,
    int? syncIntervalMinutes,
    bool? autoSync,
    DocumentStorageMode? documentStorageMode,
    int? dashboardColorIndex,
    int? dashboardTemplateIndex,
  }) =>
      SettingsModel(
        themeMode: themeMode ?? this.themeMode,
        language: language ?? this.language,
        syncMode: syncMode ?? this.syncMode,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        motivationMorningEnabled:
            motivationMorningEnabled ?? this.motivationMorningEnabled,
        motivationMorningTime: motivationMorningTime ?? this.motivationMorningTime,
        motivationEveningEnabled:
            motivationEveningEnabled ?? this.motivationEveningEnabled,
        motivationEveningTime: motivationEveningTime ?? this.motivationEveningTime,
        deadlineRemindersEnabled:
            deadlineRemindersEnabled ?? this.deadlineRemindersEnabled,
        syncIntervalMinutes: syncIntervalMinutes ?? this.syncIntervalMinutes,
        autoSync: autoSync ?? this.autoSync,
        documentStorageMode: documentStorageMode ?? this.documentStorageMode,
        dashboardColorIndex: dashboardColorIndex ?? this.dashboardColorIndex,
        dashboardTemplateIndex: dashboardTemplateIndex ?? this.dashboardTemplateIndex,
        updatedAt: DateTime.now(),
      );
}
