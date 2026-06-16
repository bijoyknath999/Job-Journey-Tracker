import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../../core/models/enums.dart';
import '../../../../core/repositories/settings_repository.dart';
import '../../../../core/services/supabase_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';

final _onboardingPageProvider = StateProvider<int>((ref) => 0);
final _selectedSyncModeProvider = StateProvider<SyncMode>((ref) => SyncMode.smartSync);

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();

  final _pages = const [
    _OnboardingPage(
      icon: Icons.work_rounded,
      title: 'Welcome to JobJourney',
      description: 'Your all-in-one career management companion. Track every opportunity from application to offer.',
    ),
    _OnboardingPage(
      icon: Icons.business_center_rounded,
      title: 'Track Job Applications',
      description: 'Add jobs, track status, manage application fees, and never lose sight of an opportunity.',
    ),
    _OnboardingPage(
      icon: Icons.event_note_rounded,
      title: 'Manage Exams & Interviews',
      description: 'Schedule exam dates and interview appointments. Get timely reminders so you\'re always prepared.',
    ),
    _OnboardingPage(
      icon: Icons.notifications_active_rounded,
      title: 'Never Miss Deadlines',
      description: 'Smart notifications for deadlines, exams, interviews, and daily motivation to keep you going.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    final current = ref.read(_onboardingPageProvider);
    if (current < 4) {
      ref.read(_onboardingPageProvider.notifier).state = current + 1;
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _finish() async {
    final syncMode = ref.read(_selectedSyncModeProvider);
    await SettingsRepository().updateSyncMode(syncMode);
    if (!mounted) return;
    final isAuth = SupabaseService.isAuthenticated;
    context.go(isAuth ? Routes.dashboard : Routes.login);
  }

  @override
  Widget build(BuildContext context) {
    final currentPage = ref.watch(_onboardingPageProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (i) =>
                    ref.read(_onboardingPageProvider.notifier).state = i,
                children: [
                  ..._pages,
                  _SyncModeSelectionPage(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  _PageIndicator(currentPage: currentPage, total: 5),
                  const SizedBox(height: 24),
                  if (currentPage < 4)
                    Row(
                      children: [
                        if (currentPage > 0)
                          Expanded(
                            child: AppButton(
                              text: 'Back',
                              outlined: true,
                              onPressed: () {
                                ref
                                    .read(_onboardingPageProvider.notifier)
                                    .state = currentPage - 1;
                                _pageController.previousPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              },
                            ),
                          ),
                        if (currentPage > 0) const SizedBox(width: 12),
                        Expanded(
                          child: AppButton(
                            text: 'Next',
                            onPressed: _next,
                          ),
                        ),
                      ],
                    )
                  else
                    AppButton(
                      text: 'Get Started',
                      onPressed: _finish,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _OnboardingPage({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 60, color: AppColors.primary),
          ),
          const SizedBox(height: 48),
          Text(
            title,
            style: AppTextStyles.displaySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            description,
            style: AppTextStyles.bodyLarge.copyWith(color: AppColors.grey500),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _SyncModeSelectionPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(_selectedSyncModeProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.sync_rounded, size: 60, color: AppColors.primary),
          const SizedBox(height: 24),
          Text('Choose Sync Mode', style: AppTextStyles.displaySmall, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            'How would you like to store your data?',
            style: AppTextStyles.bodyLarge.copyWith(color: AppColors.grey500),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          ...SyncMode.values.map((mode) => _SyncModeCard(
                mode: mode,
                isSelected: selected == mode,
                onTap: () => ref.read(_selectedSyncModeProvider.notifier).state = mode,
              )),
        ],
      ),
    );
  }
}

class _SyncModeCard extends StatelessWidget {
  final SyncMode mode;
  final bool isSelected;
  final VoidCallback onTap;

  const _SyncModeCard({
    required this.mode,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withOpacity(0.08)
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.lightBorder,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              _icon,
              color: isSelected ? AppColors.primary : AppColors.grey400,
              size: 24,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(mode.label, style: AppTextStyles.titleMedium),
                      if (mode == SyncMode.smartSync) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.secondary,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Recommended',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    mode.description,
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle_rounded, color: AppColors.primary),
          ],
        ),
      ),
    );
  }

  IconData get _icon {
    switch (mode) {
      case SyncMode.offlineOnly:
        return Icons.phonelink_off_rounded;
      case SyncMode.cloudOnly:
        return Icons.cloud_rounded;
      case SyncMode.smartSync:
        return Icons.sync_rounded;
    }
  }
}

class _PageIndicator extends StatelessWidget {
  final int currentPage;
  final int total;

  const _PageIndicator({required this.currentPage, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        total,
        (i) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: i == currentPage ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: i == currentPage ? AppColors.primary : AppColors.grey300,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }
}
