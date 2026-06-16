class AppConfig {
  static const String appName = 'JobJourney';
  static const String packageName = 'com.rootdev.job.journey';
  static const String tagline = 'Track Every Opportunity';
  static const String version = '1.0.0';
  static const int buildNumber = 1;

  static const int maxPdfSizeBytes = 2 * 1024 * 1024; // 2 MB
  static const int maxPdfSizeMB = 2;

  static const String defaultMotivationMorningTime = '09:00';
  static const String defaultMotivationEveningTime = '19:00';

  static const int syncIntervalMinutes = 15;
  static const int notificationChannelId = 1000;
}
