import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/models/enums.dart';
import '../../../../core/repositories/settings_repository.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/dashboard_color_scheme.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/utils/backup_utils.dart';
import '../../../dashboard/presentation/providers/dashboard_color_provider.dart';

final settingsProvider = Provider<SettingsRepository>((ref) => SettingsRepository());

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late SettingsRepository _repo;

  @override
  void initState() {
    super.initState();
    _repo = SettingsRepository();
  }

  Future<void> _syncMotivationNotifications() async {
    final s = _repo.getSettings();
    if (!s.notificationsEnabled) {
      await NotificationService.cancelNotification(NotificationService.morningMotivationId);
      await NotificationService.cancelNotification(NotificationService.eveningMotivationId);
      return;
    }
    if (s.motivationMorningEnabled) {
      final parts = s.motivationMorningTime.split(':');
      await NotificationService.scheduleMotivationNotification(
        id: NotificationService.morningMotivationId,
        message: 'Good morning! Keep pushing — your next opportunity awaits.',
        time: TimeOfDay(hour: int.tryParse(parts[0]) ?? 7, minute: int.tryParse(parts[1]) ?? 0),
      );
    } else {
      await NotificationService.cancelNotification(NotificationService.morningMotivationId);
    }
    if (s.motivationEveningEnabled) {
      final parts = s.motivationEveningTime.split(':');
      await NotificationService.scheduleMotivationNotification(
        id: NotificationService.eveningMotivationId,
        message: 'Great work today! Rest up and come back stronger tomorrow.',
        time: TimeOfDay(hour: int.tryParse(parts[0]) ?? 20, minute: int.tryParse(parts[1]) ?? 0),
      );
    } else {
      await NotificationService.cancelNotification(NotificationService.eveningMotivationId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = _repo.getSettings();
    final selectedColorIndex = ref.watch(dashboardColorProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          _SectionHeader(title: 'Appearance'),
          _SettingsTile(
            icon: Icons.brightness_6_rounded,
            title: 'Theme',
            subtitle: settings.themeMode == 'dark'
                ? 'Dark'
                : settings.themeMode == 'light'
                    ? 'Light'
                    : 'System',
            onTap: () => _showThemeDialog(settings.themeMode),
          ),
          const Divider(),
          _SectionHeader(title: 'Dashboard'),
          _ColorSchemePicker(selectedIndex: selectedColorIndex),
          const SizedBox(height: 8),
          _TemplatePicker(),
          const Divider(),
          _SectionHeader(title: 'Sync'),
          _SettingsTile(
            icon: Icons.sync_rounded,
            title: 'Sync Mode',
            subtitle: settings.syncMode.label,
            onTap: () => _showSyncModeDialog(settings.syncMode),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.sync_alt_rounded),
            title: const Text('Auto Sync'),
            value: settings.autoSync,
            onChanged: (v) async {
              await _repo.saveSettings(settings.copyWith(autoSync: v));
              setState(() {});
            },
          ),
          const Divider(),
          _SectionHeader(title: 'Notifications'),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_rounded),
            title: const Text('All Notifications'),
            value: settings.notificationsEnabled,
            onChanged: (v) async {
              await _repo.updateNotificationsEnabled(v);
              await _syncMotivationNotifications();
              setState(() {});
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.wb_sunny_rounded),
            title: const Text('Morning Motivation'),
            subtitle: Text(settings.motivationMorningTime),
            value: settings.motivationMorningEnabled,
            onChanged: settings.notificationsEnabled
                ? (v) async {
                    await _repo.updateMotivationMorning(enabled: v);
                    await _syncMotivationNotifications();
                    setState(() {});
                  }
                : null,
          ),
          SwitchListTile(
            secondary: const Icon(Icons.nights_stay_rounded),
            title: const Text('Evening Motivation'),
            subtitle: Text(settings.motivationEveningTime),
            value: settings.motivationEveningEnabled,
            onChanged: settings.notificationsEnabled
                ? (v) async {
                    await _repo.updateMotivationEvening(enabled: v);
                    await _syncMotivationNotifications();
                    setState(() {});
                  }
                : null,
          ),
          const Divider(),
          _SectionHeader(title: 'Backup & Restore'),
          _SettingsTile(
            icon: Icons.upload_rounded,
            title: 'Export Backup',
            subtitle: 'Export all data as JSON',
            onTap: () async {
              try {
                final file = await BackupUtils.exportBackup();
                await Share.shareXFiles([XFile(file.path)], subject: 'JobJourney Backup');
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Export failed: $e')),
                  );
                }
              }
            },
          ),
          _SettingsTile(
            icon: Icons.download_rounded,
            title: 'Import Backup',
            subtitle: 'Restore from a JSON backup file',
            onTap: () => _importBackup(),
          ),
          const Divider(),
          _SectionHeader(title: 'About'),
          const ListTile(
            leading: Icon(Icons.info_outline_rounded),
            title: Text('Version'),
            subtitle: Text('1.0.0'),
          ),
          const ListTile(
            leading: Icon(Icons.description_outlined),
            title: Text('Package'),
            subtitle: Text('com.rootdev.job.journey'),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Future<void> _showThemeDialog(String current) async {
    final options = [
      ('System', 'system'),
      ('Light', 'light'),
      ('Dark', 'dark'),
    ];

    final selected = await showDialog<String>(
      context: context,
      builder: (_) => SimpleDialog(
        title: const Text('Choose Theme'),
        children: options
            .map(
              (o) => RadioListTile<String>(
                title: Text(o.$1),
                value: o.$2,
                groupValue: current,
                onChanged: (v) => Navigator.pop(context, v),
              ),
            )
            .toList(),
      ),
    );

    if (selected != null) {
      await _repo.updateTheme(selected);
      setState(() {});
    }
  }

  Future<void> _showSyncModeDialog(SyncMode current) async {
    final selected = await showDialog<SyncMode>(
      context: context,
      builder: (_) => SimpleDialog(
        title: const Text('Sync Mode'),
        children: SyncMode.values
            .map(
              (mode) => RadioListTile<SyncMode>(
                title: Text(mode.label),
                subtitle: Text(mode.description),
                value: mode,
                groupValue: current,
                onChanged: (v) => Navigator.pop(context, v),
              ),
            )
            .toList(),
      ),
    );

    if (selected != null) {
      await _repo.updateSyncMode(selected);
      setState(() {});
    }
  }

  Future<void> _importBackup() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Select the backup JSON file from Files')),
    );
  }
}

class _ColorSchemePicker extends ConsumerWidget {
  final int selectedIndex;

  const _ColorSchemePicker({required this.selectedIndex});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presets = DashboardColorScheme.presets;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
          child: Text(
            'Color Scheme',
            style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        SizedBox(
          height: 72,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: presets.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final scheme = presets[i];
              final isSelected = i == selectedIndex;

              return GestureDetector(
                onTap: () => ref.read(dashboardColorProvider.notifier).setColorIndex(i),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: scheme.headerGradient,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? scheme.primaryColor
                              : Colors.transparent,
                          width: 3,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: scheme.primaryColor.withValues(alpha: 0.45),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                )
                              ]
                            : [],
                      ),
                      child: null,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      scheme.name,
                      style: AppTextStyles.labelSmall.copyWith(
                        fontSize: 9,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                        color: isSelected
                            ? scheme.primaryColor
                            : AppColors.grey500,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TemplatePicker extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(dashboardTemplateProvider);
    final colorScheme = ref.watch(currentDashboardSchemeProvider);

    final templates = [
      ('Classic', Icons.dashboard_rounded),
      ('Minimal', Icons.view_agenda_rounded),
      ('Bold', Icons.style_rounded),
      ('Compact', Icons.view_compact_rounded),
      ('Modern', Icons.auto_awesome_rounded),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
          child: Text(
            'Template',
            style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        SizedBox(
          height: 130,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: templates.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final (name, icon) = templates[i];
              final isSelected = i == selectedIndex;
              final isDark = Theme.of(context).brightness == Brightness.dark;
              final cardBg = isDark ? AppColors.darkCard : AppColors.lightCard;
              final borderColor = isSelected
                  ? colorScheme.primaryColor
                  : (isDark ? AppColors.darkBorder : AppColors.lightBorder);

              return GestureDetector(
                onTap: () => ref.read(dashboardTemplateProvider.notifier).setTemplateIndex(i),
                child: Stack(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 100,
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: borderColor, width: isSelected ? 2 : 1),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: colorScheme.primaryColor.withValues(alpha: 0.25),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                )
                              ]
                            : [],
                      ),
                      child: Column(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(13)),
                              child: _TemplateMiniPreview(
                                templateIndex: i,
                                gradientColors: colorScheme.headerGradient,
                                isDark: isDark,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            child: Text(
                              name,
                              style: AppTextStyles.labelSmall.copyWith(
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                color: isSelected ? colorScheme.primaryColor : AppColors.grey500,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _TemplateMiniPreview extends StatelessWidget {
  final int templateIndex;
  final List<Color> gradientColors;
  final bool isDark;

  const _TemplateMiniPreview({
    required this.templateIndex,
    required this.gradientColors,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9);
    final blockColor = isDark ? const Color(0xFF334155) : const Color(0xFFDDE3EC);

    Widget gradientHeader({double heightFraction = 0.38, BorderRadius? radius, Widget? child}) {
      return FractionallySizedBox(
        heightFactor: heightFraction,
        widthFactor: 1,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: radius,
          ),
          child: child,
        ),
      );
    }

    Widget block({double w = 1, double h = 6, double rx = 2}) => Container(
          width: w == 1 ? double.infinity : w,
          height: h,
          decoration: BoxDecoration(
            color: blockColor,
            borderRadius: BorderRadius.circular(rx),
          ),
        );

    switch (templateIndex) {
      // Classic: gradient hero with curved bottom, 2x2 grid, row actions
      case 0:
        return Stack(
          children: [
            Container(color: bg),
            gradientHeader(
              heightFraction: 0.40,
              radius: const BorderRadius.vertical(bottom: Radius.circular(10)),
            ),
            Positioned(
              bottom: 6,
              left: 6,
              right: 6,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: Container(height: 18, decoration: BoxDecoration(color: blockColor, borderRadius: BorderRadius.circular(4)))),
                      const SizedBox(width: 4),
                      Expanded(child: Container(height: 18, decoration: BoxDecoration(color: blockColor, borderRadius: BorderRadius.circular(4)))),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(child: Container(height: 18, decoration: BoxDecoration(color: blockColor, borderRadius: BorderRadius.circular(4)))),
                      const SizedBox(width: 4),
                      Expanded(child: Container(height: 18, decoration: BoxDecoration(color: blockColor, borderRadius: BorderRadius.circular(4)))),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(4, (_) => Container(width: 14, height: 14, decoration: BoxDecoration(color: blockColor, borderRadius: BorderRadius.circular(4)))),
                  ),
                ],
              ),
            ),
          ],
        );

      // Minimal: thin bar, horizontal stat row, 2x2 grid
      case 1:
        return Stack(
          children: [
            Container(color: bg),
            gradientHeader(heightFraction: 0.17),
            Positioned(
              top: 22,
              left: 6,
              right: 6,
              bottom: 6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: List.generate(
                      3,
                      (_) => Container(
                        width: 24,
                        height: 20,
                        margin: const EdgeInsets.only(right: 4),
                        decoration: BoxDecoration(color: blockColor, borderRadius: BorderRadius.circular(4)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Expanded(child: Container(height: 16, decoration: BoxDecoration(color: blockColor, borderRadius: BorderRadius.circular(4)))),
                      const SizedBox(width: 4),
                      Expanded(child: Container(height: 16, decoration: BoxDecoration(color: blockColor, borderRadius: BorderRadius.circular(4)))),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(child: Container(height: 16, decoration: BoxDecoration(color: blockColor, borderRadius: BorderRadius.circular(4)))),
                      const SizedBox(width: 4),
                      Expanded(child: Container(height: 16, decoration: BoxDecoration(color: blockColor, borderRadius: BorderRadius.circular(4)))),
                    ],
                  ),
                  const SizedBox(height: 4),
                  block(h: 7),
                  const SizedBox(height: 3),
                  block(h: 7),
                ],
              ),
            ),
          ],
        );

      // Bold: tall gradient with stat dots inside, wide action buttons
      case 2:
        return Stack(
          children: [
            Container(color: bg),
            gradientHeader(
              heightFraction: 0.52,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(6, 0, 6, 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(
                        3,
                        (_) => Container(
                          width: 20,
                          height: 14,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 56,
              left: 6,
              right: 6,
              bottom: 6,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(child: Container(height: 13, decoration: BoxDecoration(color: blockColor, borderRadius: BorderRadius.circular(3)))),
                      const SizedBox(width: 4),
                      Expanded(child: Container(height: 13, decoration: BoxDecoration(color: blockColor, borderRadius: BorderRadius.circular(3)))),
                    ],
                  ),
                  const SizedBox(height: 3),
                  block(h: 5),
                  const SizedBox(height: 2),
                  block(h: 5),
                ],
              ),
            ),
          ],
        );

      // Compact: tiny bar, 3-col stats, icon row, list items
      case 3:
        return Stack(
          children: [
            Container(color: bg),
            gradientHeader(heightFraction: 0.13),
            Positioned(
              top: 16,
              left: 6,
              right: 6,
              bottom: 6,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: List.generate(3, (j) => Expanded(
                      child: Container(
                        height: 14,
                        margin: EdgeInsets.only(right: j < 2 ? 3 : 0),
                        decoration: BoxDecoration(color: blockColor, borderRadius: BorderRadius.circular(3)),
                      ),
                    )),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: List.generate(3, (j) => Expanded(
                      child: Container(
                        height: 14,
                        margin: EdgeInsets.only(right: j < 2 ? 3 : 0),
                        decoration: BoxDecoration(color: blockColor, borderRadius: BorderRadius.circular(3)),
                      ),
                    )),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(4, (_) => Container(width: 10, height: 10, decoration: BoxDecoration(color: blockColor, shape: BoxShape.circle))),
                  ),
                  const SizedBox(height: 3),
                  block(h: 5),
                  const SizedBox(height: 2),
                  block(h: 5),
                  const SizedBox(height: 2),
                  block(h: 5),
                ],
              ),
            ),
          ],
        );

      // Modern: header with date box on right, wide stat tiles, 2x2 grid
      default:
        return Stack(
          children: [
            Container(color: bg),
            gradientHeader(
              heightFraction: 0.34,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    margin: const EdgeInsets.only(right: 8),
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 40,
              left: 6,
              right: 6,
              bottom: 6,
              child: Column(
                children: [
                  Row(
                    children: List.generate(
                      3,
                      (_) => Container(
                        width: 26,
                        height: 22,
                        margin: const EdgeInsets.only(right: 4),
                        decoration: BoxDecoration(color: blockColor, borderRadius: BorderRadius.circular(5)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(child: Container(height: 20, decoration: BoxDecoration(color: blockColor, borderRadius: BorderRadius.circular(4)))),
                      const SizedBox(width: 4),
                      Expanded(child: Container(height: 20, decoration: BoxDecoration(color: blockColor, borderRadius: BorderRadius.circular(4)))),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(child: Container(height: 20, decoration: BoxDecoration(color: blockColor, borderRadius: BorderRadius.circular(4)))),
                      const SizedBox(width: 4),
                      Expanded(child: Container(height: 20, decoration: BoxDecoration(color: blockColor, borderRadius: BorderRadius.circular(4)))),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
