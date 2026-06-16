<div align="center">

# JobJourney

### Track Every Opportunity. Land Your Dream Job.

A beautifully crafted Flutter app to manage your entire job search —
applications, exams, interviews, reminders, and documents — all in one place.

<br/>

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Supabase](https://img.shields.io/badge/Supabase-Backend-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white)](https://supabase.io)
[![Riverpod](https://img.shields.io/badge/Riverpod-2.6-blueviolet?style=for-the-badge)](https://riverpod.dev)
[![License](https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge)](LICENSE)

</div>

---

## Overview

JobJourney is an **offline-first** Flutter application designed for job seekers who want full control over their career tracking workflow. Built with a gradient design system, Material 3 components, and a smart sync architecture — it works seamlessly without internet and syncs to the cloud when available.

---

## Features

### Core Modules

| Module | Description |
|--------|-------------|
| **Dashboard** | Animated gradient overview with live stats, daily motivation, and quick actions |
| **Job Applications** | Track jobs across 8 statuses with categories, deadlines, and payment tracking |
| **Exams** | Schedule and monitor written, MCQ, online, viva, and practical exams |
| **Interviews** | Manage interview rounds with meeting links and outcome tracking |
| **Reminders** | Priority-based reminders (Low / Medium / High / Critical) with repeat options |
| **Documents** | Store resumes, CVs, cover letters, and certificates locally or in the cloud |
| **Analytics** | Visual pipeline charts of your application success rates |
| **Resources** | Curated career resources and reference links |

### Application Pipeline

```
Draft → Applied → Under Review → Exam → Interview → Selected
                                                   ↘ Rejected
```

### Job Categories

`Government` · `Bank` · `Private` · `IT` · `Software` · `Engineering` · `Healthcare` · `Teaching` · `NGO` · `Remote` · `Freelance` · `Internship` · `Others`

---

## Tech Stack

<table>
<tr>
<th>Category</th>
<th>Package / Tool</th>
<th>Purpose</th>
</tr>
<tr>
<td>Framework</td>
<td>Flutter 3.x · Dart 3.x</td>
<td>Cross-platform UI</td>
</tr>
<tr>
<td>State Management</td>
<td>flutter_riverpod 2.6</td>
<td>Reactive providers, dependency injection</td>
</tr>
<tr>
<td>Navigation</td>
<td>go_router 14.x</td>
<td>Declarative deep-link routing</td>
</tr>
<tr>
<td>Local Storage</td>
<td>Hive + hive_flutter</td>
<td>Offline-first persistence</td>
</tr>
<tr>
<td>Backend / Auth</td>
<td>Supabase</td>
<td>Cloud database, authentication</td>
</tr>
<tr>
<td>Auth Providers</td>
<td>Google Sign-In · Email/Password</td>
<td>User identity</td>
</tr>
<tr>
<td>Notifications</td>
<td>flutter_local_notifications 17</td>
<td>Reminders, daily motivation, exam/interview alerts</td>
</tr>
<tr>
<td>Charts</td>
<td>fl_chart 0.69</td>
<td>Analytics visualizations</td>
</tr>
<tr>
<td>Animations</td>
<td>flutter_animate · lottie</td>
<td>Micro-interactions and splash screens</td>
</tr>
<tr>
<td>Security</td>
<td>flutter_secure_storage · encrypt</td>
<td>Credential and data encryption (AES-256)</td>
</tr>
<tr>
<td>Design</td>
<td>Material 3 · Poppins font</td>
<td>Gradient design system, dark/light themes</td>
</tr>
</table>

---

## Project Structure

The project follows a **Clean Architecture + Feature-Sliced** layout:

```
lib/
├── core/
│   ├── config/          # Supabase config, app constants
│   ├── models/          # Hive TypeAdapters, enums
│   ├── repositories/    # Data access layer (Hive + Supabase)
│   ├── routes/          # GoRouter — all routes in one place
│   ├── services/        # Hive, Notification, Supabase, Sync
│   ├── theme/           # Colors, text styles, 10 gradient schemes
│   ├── utils/           # Validators, date utils, backup/restore
│   └── widgets/         # Shared: GradientFab, AppButton, EmptyState
│
└── features/
    ├── authentication/  # Login, signup, forgot password
    ├── dashboard/       # Home screen, stats, color scheme picker
    ├── jobs/            # Job list, detail, add, edit screens
    ├── exams/           # Exam list, detail, add
    ├── interviews/      # Interview list, detail, add
    ├── reminders/       # Reminder list, add, edit
    ├── documents/       # Document manager (local + cloud)
    ├── analytics/       # Charts and pipeline view
    ├── resources/       # Career resources
    ├── profile/         # User profile
    └── settings/        # Theme, notifications, sync, backup
```

Each feature follows `data / domain / presentation` layering with Riverpod providers bridging the layers.

---

## Sync Architecture

Three sync modes are available in Settings:

| Mode | Behavior |
|------|----------|
| **Offline Only** | All data stored locally in Hive. No network required. |
| **Cloud Only** | Data lives in Supabase. Requires connectivity to read/write. |
| **Smart Sync** | Writes to Hive first, then syncs to Supabase when online. |

A `dataRefreshProvider (StateProvider<int>)` drives reactive UI updates — every add / edit / delete increments the counter, all list providers re-read Hive immediately without manual cache invalidation.

---

## Notifications

| Type | Trigger |
|------|---------|
| **Reminder** | User-set date + time, scheduled via `zonedSchedule` with `exactAllowWhileIdle` |
| **Morning Motivation** | Daily at user-configured time, repeats via `DateTimeComponents.time` |
| **Evening Motivation** | Daily at user-configured time, repeats via `DateTimeComponents.time` |
| **Exam Alert** | Auto-scheduled 1 day before exam date |
| **Interview Alert** | Auto-scheduled 2 hours before interview time |
| **Deadline Alert** | Auto-scheduled 1 day before application deadline |

Notifications survive device reboots through the `ScheduledNotificationBootReceiver`. Motivation notifications are rescheduled on every app launch to cover reinstalls and permission grants.

---

## Dashboard Themes

**10 gradient color schemes** × **4 layout templates** — mix any combination. All feature screen headers, stat cards, and FABs follow the active scheme in real time.

| # | Theme | Gradient |
|---|-------|----------|
| 1 | Ocean Blue | `#6366F1` → `#8B5CF6` |
| 2 | Sunset | `#F97316` → `#EF4444` |
| 3 | Emerald | `#10B981` → `#059669` |
| 4 | Rose | `#F43F5E` → `#EC4899` |
| 5 | Amber | `#F59E0B` → `#D97706` |
| 6 | Cyan | `#06B6D4` → `#0284C7` |
| … | + 4 more | — |

---

## Screenshots

> *Add your screenshots here*

| Dashboard | Jobs | Reminders | Analytics |
|:---------:|:----:|:---------:|:---------:|
| ![Dashboard](screenshots/dashboard.png) | ![Jobs](screenshots/jobs.png) | ![Reminders](screenshots/reminders.png) | ![Analytics](screenshots/analytics.png) |

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) `>= 3.x`
- A [Supabase](https://supabase.com) project (free tier works)
- Android Studio or VS Code

### 1 · Clone

```bash
git clone https://github.com/your-username/job-journey.git
cd job-journey
```

### 2 · Install dependencies

```bash
flutter pub get
```

### 3 · Configure Supabase

Create or update `lib/core/config/supabase_config.dart`:

```dart
class SupabaseConfig {
  static const String url     = 'YOUR_SUPABASE_PROJECT_URL';
  static const String anonKey = 'YOUR_SUPABASE_ANON_KEY';
}
```

Run the schema against your Supabase project:

```sql
-- supabase_schema.sql (included in the repo)
```

### 4 · Run

```bash
flutter run
```

### 5 · Build for release

```bash
# Android APK
flutter build apk --release

# Android App Bundle (Play Store)
flutter build appbundle --release

# iOS
flutter build ipa --release
```

---

## Android Permissions

The following permissions are declared in `AndroidManifest.xml`:

| Permission | Reason |
|------------|--------|
| `POST_NOTIFICATIONS` | Display reminders and motivation alerts |
| `SCHEDULE_EXACT_ALARM` | Exact alarm scheduling (Android 12+) |
| `USE_EXACT_ALARM` | Exact alarm fallback |
| `RECEIVE_BOOT_COMPLETED` | Reschedule notifications after reboot |
| `VIBRATE` · `WAKE_LOCK` | Notification delivery |

---

## Backup & Restore

- **Export** — Serializes all local Hive data to a JSON file, shared via the native share sheet.
- **Import** — Reads a previously exported file and restores all records.

No third-party cloud is required for backup — it's a plain file you can store anywhere.

---

## Security

| Layer | Implementation |
|-------|----------------|
| Auth tokens | `flutter_secure_storage` → iOS Keychain / Android Keystore |
| Sensitive data | AES-256 encryption via `encrypt` + `pointycastle` |
| Supabase RLS | Row-level security ensures users only access their own data |

---

## Contributing

Contributions are welcome! Please follow these steps:

1. **Fork** the repository
2. **Create** a feature branch: `git checkout -b feature/your-feature`
3. **Commit** your changes with a clear message
4. **Push** to your fork: `git push origin feature/your-feature`
5. **Open** a Pull Request describing what you changed and why

Run `flutter analyze` before submitting. Follow the existing naming conventions and keep widgets focused on a single responsibility.

---

## License

```
MIT License  Copyright (c) 2024 JobJourney

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
```

---

<div align="center">

Built with Flutter &nbsp;·&nbsp; Powered by Supabase &nbsp;·&nbsp; Designed for job seekers

</div>
