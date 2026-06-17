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
import '../../../authentication/presentation/providers/auth_provider.dart';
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
    final colorScheme = ref.watch(currentDashboardSchemeProvider);
    final user = ref.watch(authStateProvider).user;
    final name = user?.userMetadata?['full_name'] as String? ?? 'User';
    final email = user?.email ?? '';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _GradientHeader(colors: colorScheme.headerGradient),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ── Profile card ─────────────────────────────
                _ProfileCard(
                  name: name,
                  email: email,
                  initial: initial,
                  primaryColor: colorScheme.primaryColor,
                  gradient: colorScheme.headerGradient,
                  isDark: isDark,
                ),
                const SizedBox(height: 24),

                // ── Color Theme ──────────────────────────────
                _SectionTitle(title: 'Color Theme', icon: Icons.palette_outlined),
                const SizedBox(height: 10),
                _Card(
                  isDark: isDark,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                        child: Text(
                          'Dashboard color scheme',
                          style: AppTextStyles.bodySmall.copyWith(color: AppColors.grey500),
                        ),
                      ),
                      SizedBox(
                        height: 84,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          scrollDirection: Axis.horizontal,
                          itemCount: DashboardColorScheme.presets.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 10),
                          itemBuilder: (context, i) {
                            final scheme = DashboardColorScheme.presets[i];
                            final isSelected = i == selectedColorIndex;
                            return GestureDetector(
                              onTap: () => ref.read(dashboardColorProvider.notifier).setColorIndex(i),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    width: 52,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: scheme.headerGradient,
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isSelected ? Colors.white : Colors.transparent,
                                        width: 2.5,
                                      ),
                                      boxShadow: isSelected
                                          ? [BoxShadow(color: scheme.primaryColor.withValues(alpha: 0.45), blurRadius: 12, offset: const Offset(0, 4))]
                                          : [],
                                    ),
                                    child: isSelected
                                        ? const Icon(Icons.check_rounded, color: Colors.white, size: 22)
                                        : null,
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    scheme.name,
                                    style: AppTextStyles.labelSmall.copyWith(
                                      fontSize: 9,
                                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                                      color: isSelected ? scheme.primaryColor : AppColors.grey500,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ── Appearance ───────────────────────────────
                _SectionTitle(title: 'Appearance', icon: Icons.brightness_6_rounded),
                const SizedBox(height: 10),
                _Card(
                  isDark: isDark,
                  child: _SettingsRow(
                    icon: Icons.brightness_6_rounded,
                    iconColor: colorScheme.primaryColor,
                    title: 'Theme',
                    trailing: _Badge(
                      label: settings.themeMode == 'dark'
                          ? 'Dark'
                          : settings.themeMode == 'light'
                              ? 'Light'
                              : 'System',
                      color: colorScheme.primaryColor,
                    ),
                    onTap: () => _showThemeDialog(settings.themeMode),
                    showDivider: false,
                  ),
                ),
                const SizedBox(height: 20),

                // ── Sync ─────────────────────────────────────
                _SectionTitle(title: 'Sync', icon: Icons.sync_rounded),
                const SizedBox(height: 10),
                _Card(
                  isDark: isDark,
                  child: Column(
                    children: [
                      _SettingsRow(
                        icon: Icons.sync_rounded,
                        iconColor: AppColors.info,
                        title: 'Sync Mode',
                        trailing: _Badge(label: settings.syncMode.label, color: AppColors.info),
                        onTap: () => _showSyncModeDialog(settings.syncMode),
                      ),
                      _SwitchRow(
                        icon: Icons.sync_alt_rounded,
                        iconColor: AppColors.success,
                        title: 'Auto Sync',
                        value: settings.autoSync,
                        onChanged: (v) async {
                          await _repo.saveSettings(settings.copyWith(autoSync: v));
                          setState(() {});
                        },
                        showDivider: false,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ── Notifications ─────────────────────────────
                _SectionTitle(title: 'Notifications', icon: Icons.notifications_outlined),
                const SizedBox(height: 10),
                _Card(
                  isDark: isDark,
                  child: Column(
                    children: [
                      _SwitchRow(
                        icon: Icons.notifications_rounded,
                        iconColor: AppColors.warning,
                        title: 'All Notifications',
                        value: settings.notificationsEnabled,
                        onChanged: (v) async {
                          await _repo.updateNotificationsEnabled(v);
                          await _syncMotivationNotifications();
                          setState(() {});
                        },
                      ),
                      _SwitchRow(
                        icon: Icons.wb_sunny_rounded,
                        iconColor: const Color(0xFFF59E0B),
                        title: 'Morning Motivation',
                        subtitle: settings.motivationMorningTime,
                        value: settings.motivationMorningEnabled,
                        enabled: settings.notificationsEnabled,
                        onChanged: settings.notificationsEnabled
                            ? (v) async {
                                await _repo.updateMotivationMorning(enabled: v);
                                await _syncMotivationNotifications();
                                setState(() {});
                              }
                            : null,
                      ),
                      _SwitchRow(
                        icon: Icons.nights_stay_rounded,
                        iconColor: const Color(0xFF6366F1),
                        title: 'Evening Motivation',
                        subtitle: settings.motivationEveningTime,
                        value: settings.motivationEveningEnabled,
                        enabled: settings.notificationsEnabled,
                        onChanged: settings.notificationsEnabled
                            ? (v) async {
                                await _repo.updateMotivationEvening(enabled: v);
                                await _syncMotivationNotifications();
                                setState(() {});
                              }
                            : null,
                        showDivider: false,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ── Backup ────────────────────────────────────
                _SectionTitle(title: 'Backup & Restore', icon: Icons.backup_outlined),
                const SizedBox(height: 10),
                _Card(
                  isDark: isDark,
                  child: Column(
                    children: [
                      _SettingsRow(
                        icon: Icons.upload_rounded,
                        iconColor: AppColors.success,
                        title: 'Export Backup',
                        subtitle: 'Export all data as JSON',
                        onTap: () async {
                          try {
                            final file = await BackupUtils.exportBackup();
                            await Share.shareXFiles([XFile(file.path)], subject: 'JobJourney Backup');
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Export failed: $e')));
                            }
                          }
                        },
                      ),
                      _SettingsRow(
                        icon: Icons.download_rounded,
                        iconColor: AppColors.info,
                        title: 'Import Backup',
                        subtitle: 'Restore from JSON backup',
                        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Select the backup JSON file from Files')),
                        ),
                        showDivider: false,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ── About ─────────────────────────────────────
                _SectionTitle(title: 'About', icon: Icons.info_outline_rounded),
                const SizedBox(height: 10),
                _Card(
                  isDark: isDark,
                  child: Column(
                    children: [
                      _SettingsRow(
                        icon: Icons.verified_rounded,
                        iconColor: colorScheme.primaryColor,
                        title: 'Version',
                        trailing: _Badge(label: '1.0.0', color: AppColors.grey500),
                      ),
                      _SettingsRow(
                        icon: Icons.apps_rounded,
                        iconColor: AppColors.grey400,
                        title: 'Package',
                        trailing: _Badge(label: 'com.rootdev.job', color: AppColors.grey500),
                        showDivider: false,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // ── Sign out ──────────────────────────────────
                _SignOutButton(
                  onTap: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Sign out?'),
                        content: const Text('You will need to sign in again to access your data.'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Sign out', style: TextStyle(color: AppColors.error)),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true && context.mounted) {
                      await ref.read(authStateProvider.notifier).signOut();
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showThemeDialog(String current) async {
    final options = [('System', 'system'), ('Light', 'light'), ('Dark', 'dark')];
    final selected = await showDialog<String>(
      context: context,
      builder: (_) => SimpleDialog(
        title: const Text('Choose Theme'),
        children: options
            .map((o) => RadioListTile<String>(
                  title: Text(o.$1),
                  value: o.$2,
                  groupValue: current,
                  onChanged: (v) => Navigator.pop(context, v),
                ))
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
            .map((mode) => RadioListTile<SyncMode>(
                  title: Text(mode.label),
                  subtitle: Text(mode.description),
                  value: mode,
                  groupValue: current,
                  onChanged: (v) => Navigator.pop(context, v),
                ))
            .toList(),
      ),
    );
    if (selected != null) {
      await _repo.updateSyncMode(selected);
      setState(() {});
    }
  }
}

// ── Gradient header ────────────────────────────────────────────────

class _GradientHeader extends StatelessWidget {
  final List<Color> colors;
  const _GradientHeader({required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: Stack(
        children: [
          Positioned(top: -40, right: -40, child: _Bubble(160, 0.07)),
          Positioned(top: 20, right: 80, child: _Bubble(50, 0.10)),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 20),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const Text(
                    'Settings',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final double size;
  final double alpha;
  const _Bubble(this.size, this.alpha);

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: alpha)),
      );
}

// ── Profile card ───────────────────────────────────────────────────

class _ProfileCard extends StatelessWidget {
  final String name;
  final String email;
  final String initial;
  final Color primaryColor;
  final List<Color> gradient;
  final bool isDark;

  const _ProfileCard({
    required this.name,
    required this.email,
    required this.initial,
    required this.primaryColor,
    required this.gradient,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(20),
        boxShadow: isDark
            ? null
            : [BoxShadow(color: primaryColor.withValues(alpha: 0.08), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: gradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                initial,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (email.isNotEmpty)
                  Text(
                    email,
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.grey500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Pro',
              style: AppTextStyles.labelSmall.copyWith(color: primaryColor, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Section title ──────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SectionTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.grey400),
        const SizedBox(width: 6),
        Text(
          title.toUpperCase(),
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.grey400,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

// ── Card container ─────────────────────────────────────────────────

class _Card extends StatelessWidget {
  final Widget child;
  final bool isDark;
  const _Card({required this.child, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isDark ? AppColors.darkCard : AppColors.lightCard,
      borderRadius: BorderRadius.circular(16),
      child: ClipRRect(borderRadius: BorderRadius.circular(16), child: child),
    );
  }
}

// ── Settings row ───────────────────────────────────────────────────

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showDivider;

  const _SettingsRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          title: Text(title, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
          subtitle: subtitle != null
              ? Text(subtitle!, style: AppTextStyles.labelSmall.copyWith(color: AppColors.grey500))
              : null,
          trailing: trailing ??
              (onTap != null ? const Icon(Icons.chevron_right_rounded, color: AppColors.grey400, size: 20) : null),
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        ),
        if (showDivider) const Divider(indent: 68, endIndent: 16, height: 1, thickness: 0.8),
      ],
    );
  }
}

// ── Switch row ─────────────────────────────────────────────────────

class _SwitchRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final bool value;
  final bool enabled;
  final ValueChanged<bool>? onChanged;
  final bool showDivider;

  const _SwitchRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
    required this.value,
    this.enabled = true,
    this.onChanged,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SwitchListTile(
          secondary: Opacity(
            opacity: enabled ? 1.0 : 0.4,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
          ),
          title: Opacity(
            opacity: enabled ? 1.0 : 0.5,
            child: Text(title, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
          ),
          subtitle: subtitle != null
              ? Opacity(
                  opacity: enabled ? 1.0 : 0.5,
                  child: Text(subtitle!, style: AppTextStyles.labelSmall.copyWith(color: AppColors.grey500)),
                )
              : null,
          value: value,
          onChanged: onChanged,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        ),
        if (showDivider) const Divider(indent: 68, endIndent: 16, height: 1, thickness: 0.8),
      ],
    );
  }
}

// ── Badge ──────────────────────────────────────────────────────────

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelSmall.copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

// ── Sign out button ────────────────────────────────────────────────

class _SignOutButton extends StatelessWidget {
  final VoidCallback onTap;
  const _SignOutButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: isDark ? 0.18 : 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.25)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.logout_rounded, color: AppColors.error, size: 20),
            const SizedBox(width: 8),
            Text(
              'Sign Out',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.error, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
