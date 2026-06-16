import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../services/hive_service.dart';
import '../models/job_model.dart';
import '../models/exam_model.dart';
import '../models/interview_model.dart';
import '../models/reminder_model.dart';
import '../models/document_model.dart';
import '../models/favorite_link_model.dart';

class BackupUtils {
  static Future<File> exportBackup() async {
    final data = {
      'version': '1.0.0',
      'exported_at': DateTime.now().toIso8601String(),
      'jobs': HiveService.jobsBox.values.map((j) => j.toJson()).toList(),
      'exams': HiveService.examsBox.values.map((e) => e.toJson()).toList(),
      'interviews':
          HiveService.interviewsBox.values.map((i) => i.toJson()).toList(),
      'reminders':
          HiveService.remindersBox.values.map((r) => r.toJson()).toList(),
      'documents':
          HiveService.documentsBox.values.map((d) => d.toJson()).toList(),
      'favorites':
          HiveService.favoritesBox.values.map((f) => f.toJson()).toList(),
    };

    final jsonStr = const JsonEncoder.withIndent('  ').convert(data);
    final dir = await getApplicationDocumentsDirectory();
    final fileName =
        'jobjourney_backup_${DateTime.now().millisecondsSinceEpoch}.json';
    final file = File(path.join(dir.path, fileName));
    await file.writeAsString(jsonStr);
    return file;
  }

  static Future<bool> importBackup(File file) async {
    try {
      final jsonStr = await file.readAsString();
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;

      final jobsData = data['jobs'] as List<dynamic>? ?? [];
      for (final jobData in jobsData) {
        final job = JobModel.fromJson(jobData as Map<String, dynamic>);
        await HiveService.jobsBox.put(job.id, job);
      }

      final examsData = data['exams'] as List<dynamic>? ?? [];
      for (final examData in examsData) {
        final exam = ExamModel.fromJson(examData as Map<String, dynamic>);
        await HiveService.examsBox.put(exam.id, exam);
      }

      final interviewsData = data['interviews'] as List<dynamic>? ?? [];
      for (final interviewData in interviewsData) {
        final interview =
            InterviewModel.fromJson(interviewData as Map<String, dynamic>);
        await HiveService.interviewsBox.put(interview.id, interview);
      }

      final remindersData = data['reminders'] as List<dynamic>? ?? [];
      for (final reminderData in remindersData) {
        final reminder =
            ReminderModel.fromJson(reminderData as Map<String, dynamic>);
        await HiveService.remindersBox.put(reminder.id, reminder);
      }

      return true;
    } catch (_) {
      return false;
    }
  }
}
