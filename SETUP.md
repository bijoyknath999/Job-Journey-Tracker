# JobJourney — Setup Guide

## Prerequisites
- Flutter 3.x (stable)
- Android Studio / VS Code
- Supabase account

---

## 1. Supabase Setup

1. Create a new Supabase project at https://supabase.com
2. Go to **SQL Editor** and run the entire contents of `supabase_schema.sql`
3. Enable Google OAuth in **Authentication → Providers → Google**
4. Copy your **Project URL** and **Anon Key** from **Settings → API**

---

## 2. Configure Supabase Keys

Open `lib/core/config/supabase_config.dart` and replace:

```dart
static const String supabaseUrl = 'YOUR_SUPABASE_URL';
static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
```

Or pass them via `--dart-define`:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://xxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

---

## 3. Add Fonts

Download **Poppins** from Google Fonts and place the `.ttf` files in `assets/fonts/`:

- `Poppins-Regular.ttf`
- `Poppins-Medium.ttf`
- `Poppins-SemiBold.ttf`
- `Poppins-Bold.ttf`

---

## 4. Add App Icons

Replace the default icons using `flutter_launcher_icons` or manually:
- Android: `android/app/src/main/res/mipmap-*/ic_launcher.png`
- iOS: `ios/Runner/Assets.xcassets/AppIcon.appiconset/`

---

## 5. Install Dependencies

```bash
flutter pub get
```

---

## 6. Run the App

```bash
flutter run
```

---

## Package Name
`com.rootdev.job.journey`

---

## Architecture

```
lib/
  core/
    config/       # Supabase + App config
    constants/    # Routes, Hive boxes, App constants
    models/       # Hive models + enums (with .g.dart adapters)
    services/     # Hive, Supabase, Notifications, PDF, Sync
    repositories/ # Business logic repositories
    theme/        # AppTheme, AppColors, AppTextStyles
    utils/        # Validators, Encryption, Date utils, Backup
    widgets/      # Shared UI components
    routes/       # GoRouter configuration
  features/
    authentication/
    onboarding/
    dashboard/
    jobs/
    exams/
    interviews/
    reminders/
    documents/
    resources/
    analytics/
    profile/
    settings/
  main.dart
```

---

## Key Design Decisions

- **Offline-first**: All data written to Hive first; sync queue sends changes to Supabase when online
- **Hive type adapters**: Pre-generated `.g.dart` files included (no need to run build_runner for models)
- **Secure credentials**: Portal username/passwords stored in `FlutterSecureStorage` with AES encryption, never in Hive or Supabase
- **PDF limit**: 2 MB hard limit; auto-compression attempted before rejection
- **Notifications**: Persist across device reboots via `BOOT_COMPLETED` receiver

---

## Notes for Production

1. Add proper app signing in `android/app/build.gradle.kts`
2. Set up `google-services.json` if using FCM
3. Configure deep link verification for Google OAuth
4. Replace `supabase_schema.sql` secrets with environment variables in CI/CD
