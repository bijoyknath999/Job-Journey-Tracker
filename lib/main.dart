import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/routes/app_router.dart';
import 'core/services/hive_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/supabase_service.dart';
import 'core/theme/app_theme.dart';
import 'core/repositories/settings_repository.dart';

Future<void> _scheduleMotivationNotifications() async {
  final settings = SettingsRepository().getSettings();
  if (!settings.notificationsEnabled) return;
  if (settings.motivationMorningEnabled) {
    final parts = settings.motivationMorningTime.split(':');
    await NotificationService.scheduleMotivationNotification(
      id: NotificationService.morningMotivationId,
      message: 'Good morning! Keep pushing — your next opportunity awaits.',
      time: TimeOfDay(hour: int.tryParse(parts[0]) ?? 7, minute: int.tryParse(parts[1]) ?? 0),
    );
  }
  if (settings.motivationEveningEnabled) {
    final parts = settings.motivationEveningTime.split(':');
    await NotificationService.scheduleMotivationNotification(
      id: NotificationService.eveningMotivationId,
      message: 'Great work today! Rest up and come back stronger tomorrow.',
      time: TimeOfDay(hour: int.tryParse(parts[0]) ?? 20, minute: int.tryParse(parts[1]) ?? 0),
    );
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await HiveService.init();
  await SupabaseService.init();
  await NotificationService.init();
  await NotificationService.requestPermission();
  await NotificationService.requestExactAlarmPermission();
  await _scheduleMotivationNotifications();

  runApp(const ProviderScope(child: JobJourneyApp()));
}

class JobJourneyApp extends ConsumerWidget {
  const JobJourneyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final settings = SettingsRepository().getSettings();

    final themeMode = switch (settings.themeMode) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    };

    return MaterialApp.router(
      title: 'JobJourney',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
