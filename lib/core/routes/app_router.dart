import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../constants/route_constants.dart';
import '../../features/authentication/presentation/providers/auth_provider.dart';
import '../../features/authentication/presentation/screens/login_screen.dart';
import '../../features/authentication/presentation/screens/signup_screen.dart';
import '../../features/authentication/presentation/screens/forgot_password_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/jobs/presentation/screens/jobs_list_screen.dart';
import '../../features/jobs/presentation/screens/add_job_screen.dart';
import '../../features/jobs/presentation/screens/job_detail_screen.dart';
import '../../features/jobs/presentation/screens/edit_job_screen.dart';
import '../../features/exams/presentation/screens/exams_list_screen.dart';
import '../../features/exams/presentation/screens/add_exam_screen.dart';
import '../../features/exams/presentation/screens/exam_detail_screen.dart';
import '../../features/interviews/presentation/screens/interviews_list_screen.dart';
import '../../features/interviews/presentation/screens/add_interview_screen.dart';
import '../../features/interviews/presentation/screens/interview_detail_screen.dart';
import '../../features/reminders/presentation/screens/reminders_list_screen.dart';
import '../../features/reminders/presentation/screens/add_reminder_screen.dart';
import '../../features/reminders/presentation/screens/edit_reminder_screen.dart';
import '../../features/documents/presentation/screens/documents_screen.dart';
import '../../features/resources/presentation/screens/resources_screen.dart';
import '../../features/analytics/presentation/screens/analytics_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../widgets/main_scaffold.dart';
import '../services/supabase_service.dart';

final _rootKey = GlobalKey<NavigatorState>();
final _shellKey = GlobalKey<NavigatorState>();

class _AuthChangeNotifier extends ChangeNotifier {
  late final StreamSubscription<dynamic> _sub;

  _AuthChangeNotifier() {
    _sub = SupabaseService.authStateChanges.listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = _AuthChangeNotifier();
  ref.onDispose(notifier.dispose);

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: Routes.splash,
    refreshListenable: notifier,
    redirect: (context, state) {
      final isAuth = SupabaseService.isAuthenticated;
      final onAuthScreen = state.matchedLocation == Routes.login ||
          state.matchedLocation == Routes.signup ||
          state.matchedLocation == Routes.forgotPassword;
      final onOnboarding = state.matchedLocation == Routes.onboarding;
      final onSplash = state.matchedLocation == Routes.splash;

      if (onSplash) return null;
      if (!isAuth && !onAuthScreen && !onOnboarding) return Routes.login;
      if (isAuth && onAuthScreen) return Routes.dashboard;

      return null;
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (ctx, state) => const SplashScreen(),
      ),
      GoRoute(
        path: Routes.onboarding,
        builder: (ctx, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: Routes.login,
        builder: (ctx, state) => const LoginScreen(),
      ),
      GoRoute(
        path: Routes.signup,
        builder: (ctx, state) => const SignupScreen(),
      ),
      GoRoute(
        path: Routes.forgotPassword,
        builder: (ctx, state) => const ForgotPasswordScreen(),
      ),
      ShellRoute(
        navigatorKey: _shellKey,
        builder: (ctx, state, child) => MainScaffold(child: child),
        routes: [
          GoRoute(
            path: Routes.dashboard,
            builder: (ctx, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: Routes.jobs,
            builder: (ctx, state) => const JobsListScreen(),
            routes: [
              GoRoute(
                path: 'add',
                parentNavigatorKey: _rootKey,
                builder: (ctx, state) => const AddJobScreen(),
              ),
              GoRoute(
                path: ':id',
                parentNavigatorKey: _rootKey,
                builder: (ctx, state) =>
                    JobDetailScreen(jobId: state.pathParameters['id']!),
                routes: [
                  GoRoute(
                    path: 'edit',
                    parentNavigatorKey: _rootKey,
                    builder: (ctx, state) =>
                        EditJobScreen(jobId: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: Routes.exams,
            builder: (ctx, state) => const ExamsListScreen(),
            routes: [
              GoRoute(
                path: 'add',
                parentNavigatorKey: _rootKey,
                builder: (ctx, state) => const AddExamScreen(),
              ),
              GoRoute(
                path: ':id',
                parentNavigatorKey: _rootKey,
                builder: (ctx, state) =>
                    ExamDetailScreen(examId: state.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(
            path: Routes.interviews,
            builder: (ctx, state) => const InterviewsListScreen(),
            routes: [
              GoRoute(
                path: 'add',
                parentNavigatorKey: _rootKey,
                builder: (ctx, state) => const AddInterviewScreen(),
              ),
              GoRoute(
                path: ':id',
                parentNavigatorKey: _rootKey,
                builder: (ctx, state) =>
                    InterviewDetailScreen(interviewId: state.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(
            path: Routes.reminders,
            builder: (ctx, state) => const RemindersListScreen(),
            routes: [
              GoRoute(
                path: 'add',
                parentNavigatorKey: _rootKey,
                builder: (ctx, state) => const AddReminderScreen(),
              ),
              GoRoute(
                path: ':id',
                parentNavigatorKey: _rootKey,
                builder: (ctx, state) =>
                    EditReminderScreen(reminderId: state.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(
            path: Routes.documents,
            builder: (ctx, state) => const DocumentsScreen(),
          ),
          GoRoute(
            path: Routes.resources,
            builder: (ctx, state) => const ResourcesScreen(),
          ),
          GoRoute(
            path: Routes.analytics,
            builder: (ctx, state) => const AnalyticsScreen(),
          ),
          GoRoute(
            path: Routes.profile,
            builder: (ctx, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: Routes.settings,
            builder: (ctx, state) => const SettingsScreen(),
          ),
        ],
      ),
    ],
  );
});

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  bool _navigated = false;
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut),
    );
    _ctrl.forward();
    Future.delayed(const Duration(seconds: 2, milliseconds: 500), _navigate);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _navigate() {
    if (_navigated || !mounted) return;
    _navigated = true;
    final isAuth = SupabaseService.isAuthenticated;
    context.go(isAuth ? Routes.dashboard : Routes.login);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authStateProvider, (_, __) => _navigate());
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E3A8A), Color(0xFF2563EB), Color(0xFF6D28D9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -60,
              right: -60,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            Positioned(
              bottom: -80,
              left: -40,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.04),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: FadeTransition(
                      opacity: _fade,
                      child: ScaleTransition(
                        scale: _scale,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 96,
                              height: 96,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(28),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.25),
                                    blurRadius: 40,
                                    offset: const Offset(0, 16),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.work_rounded,
                                size: 52,
                                color: Color(0xFF2563EB),
                              ),
                            ),
                            const SizedBox(height: 28),
                            const Text(
                              'JobJourney',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.white,
                                fontSize: 36,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -1.0,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Track Every Opportunity',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 52),
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white.withValues(alpha: 0.5),
                      ),
                    ),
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
