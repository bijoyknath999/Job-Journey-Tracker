import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/repositories/settings_repository.dart';
import '../../../../core/theme/dashboard_color_scheme.dart';

class DashboardColorNotifier extends StateNotifier<int> {
  final SettingsRepository _repo;

  DashboardColorNotifier(this._repo) : super(_repo.getSettings().dashboardColorIndex);

  Future<void> setColorIndex(int index) async {
    await _repo.updateDashboardColorIndex(index);
    state = index;
  }
}

final dashboardColorProvider = StateNotifierProvider<DashboardColorNotifier, int>((ref) {
  return DashboardColorNotifier(SettingsRepository());
});

final currentDashboardSchemeProvider = Provider<DashboardColorScheme>((ref) {
  final index = ref.watch(dashboardColorProvider);
  final presets = DashboardColorScheme.presets;
  return presets[index.clamp(0, presets.length - 1)];
});

class DashboardTemplateNotifier extends StateNotifier<int> {
  final SettingsRepository _repo;

  DashboardTemplateNotifier(this._repo) : super(_repo.getSettings().dashboardTemplateIndex);

  Future<void> setTemplateIndex(int index) async {
    await _repo.updateDashboardTemplateIndex(index);
    state = index;
  }
}

final dashboardTemplateProvider = StateNotifierProvider<DashboardTemplateNotifier, int>((ref) {
  return DashboardTemplateNotifier(SettingsRepository());
});
