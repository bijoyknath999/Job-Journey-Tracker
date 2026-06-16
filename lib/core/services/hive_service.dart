import 'package:hive_flutter/hive_flutter.dart';
import '../models/enums.dart';
import '../models/user_model.dart';
import '../models/job_model.dart';
import '../models/document_model.dart';
import '../models/exam_model.dart';
import '../models/interview_model.dart';
import '../models/reminder_model.dart';
import '../models/settings_model.dart';
import '../models/favorite_link_model.dart';
import '../models/sync_queue_item_model.dart';
import '../constants/hive_constants.dart';

class HiveService {
  static Future<void> init() async {
    await Hive.initFlutter();
    _registerAdapters();
    await _openBoxes();
  }

  static void _registerAdapters() {
    Hive.registerAdapter(UserModelAdapter());
    Hive.registerAdapter(JobModelAdapter());
    Hive.registerAdapter(DocumentModelAdapter());
    Hive.registerAdapter(ExamModelAdapter());
    Hive.registerAdapter(InterviewModelAdapter());
    Hive.registerAdapter(ReminderModelAdapter());
    Hive.registerAdapter(SettingsModelAdapter());
    Hive.registerAdapter(FavoriteLinkModelAdapter());
    Hive.registerAdapter(SyncQueueItemModelAdapter());

    // Enum adapters
    Hive.registerAdapter(ApplicationStatusAdapter());
    Hive.registerAdapter(PaymentStatusAdapter());
    Hive.registerAdapter(JobCategoryAdapter());
    Hive.registerAdapter(ExamTypeAdapter());
    Hive.registerAdapter(InterviewStatusAdapter());
    Hive.registerAdapter(ReminderTypeAdapter());
    Hive.registerAdapter(ReminderPriorityAdapter());
    Hive.registerAdapter(SyncModeAdapter());
    Hive.registerAdapter(DocumentTypeAdapter());
    Hive.registerAdapter(DocumentStorageModeAdapter());
  }

  static Future<void> _openBoxes() async {
    await Future.wait([
      Hive.openBox<UserModel>(HiveBoxes.users),
      Hive.openBox<JobModel>(HiveBoxes.jobs),
      Hive.openBox<DocumentModel>(HiveBoxes.documents),
      Hive.openBox<ExamModel>(HiveBoxes.exams),
      Hive.openBox<InterviewModel>(HiveBoxes.interviews),
      Hive.openBox<ReminderModel>(HiveBoxes.reminders),
      Hive.openBox<SettingsModel>(HiveBoxes.settings),
      Hive.openBox<FavoriteLinkModel>(HiveBoxes.favorites),
      Hive.openBox<SyncQueueItemModel>(HiveBoxes.syncQueue),
    ]);
  }

  static Box<T> box<T>(String boxName) => Hive.box<T>(boxName);

  static Box<JobModel> get jobsBox => Hive.box<JobModel>(HiveBoxes.jobs);
  static Box<ExamModel> get examsBox => Hive.box<ExamModel>(HiveBoxes.exams);
  static Box<InterviewModel> get interviewsBox =>
      Hive.box<InterviewModel>(HiveBoxes.interviews);
  static Box<ReminderModel> get remindersBox =>
      Hive.box<ReminderModel>(HiveBoxes.reminders);
  static Box<DocumentModel> get documentsBox =>
      Hive.box<DocumentModel>(HiveBoxes.documents);
  static Box<SettingsModel> get settingsBox =>
      Hive.box<SettingsModel>(HiveBoxes.settings);
  static Box<FavoriteLinkModel> get favoritesBox =>
      Hive.box<FavoriteLinkModel>(HiveBoxes.favorites);
  static Box<SyncQueueItemModel> get syncQueueBox =>
      Hive.box<SyncQueueItemModel>(HiveBoxes.syncQueue);
  static Box<UserModel> get usersBox => Hive.box<UserModel>(HiveBoxes.users);

  static Future<void> clearAll() async {
    await Future.wait([
      jobsBox.clear(),
      examsBox.clear(),
      interviewsBox.clear(),
      remindersBox.clear(),
      documentsBox.clear(),
      favoritesBox.clear(),
      syncQueueBox.clear(),
    ]);
  }

  static Future<void> closeAll() async {
    await Hive.close();
  }
}
