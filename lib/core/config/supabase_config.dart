class SupabaseConfig {
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://pevuvkkyttlejiggqgod.supabase.co',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBldnV2a2t5dHRsZWppZ2dxZ29kIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODE1MDYxNDUsImV4cCI6MjA5NzA4MjE0NX0.K9wz0SDnRn96YudU9_L5SP-CBj7DKnwAOf5hIEUTQhA',
  );

  // Table names
  static const String profilesTable = 'profiles';
  static const String jobsTable = 'jobs';
  static const String documentsTable = 'documents';
  static const String examsTable = 'exams';
  static const String interviewsTable = 'interviews';
  static const String remindersTable = 'reminders';
  static const String favoriteLinksTable = 'favorite_links';
  static const String settingsTable = 'settings';
  static const String statisticsTable = 'statistics';
  static const String syncLogsTable = 'sync_logs';

  // Storage buckets
  static const String documentsBucket = 'documents';
  static const String profilesBucket = 'profiles';
}
