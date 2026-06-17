import 'package:flutter/material.dart';

class DashboardColorScheme {
  final String name;
  final List<Color> headerGradient;
  final List<Color> cardGradient;

  const DashboardColorScheme({
    required this.name,
    required this.headerGradient,
    required this.cardGradient,
  });

  Color get primaryColor => headerGradient[1];

  static const List<DashboardColorScheme> presets = [
    // 0 — Indigo (default)
    DashboardColorScheme(
      name: 'Indigo',
      headerGradient: [Color(0xFF4F46E5), Color(0xFF6366F1), Color(0xFF8B5CF6)],
      cardGradient: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
    ),
    // 1 — Ocean
    DashboardColorScheme(
      name: 'Ocean',
      headerGradient: [Color(0xFF0E7490), Color(0xFF0891B2), Color(0xFF06B6D4)],
      cardGradient: [Color(0xFF0891B2), Color(0xFF06B6D4)],
    ),
    // 2 — Sunset
    DashboardColorScheme(
      name: 'Sunset',
      headerGradient: [Color(0xFFB91C1C), Color(0xFFDC2626), Color(0xFFEA580C)],
      cardGradient: [Color(0xFFDC2626), Color(0xFFEA580C)],
    ),
    // 3 — Forest
    DashboardColorScheme(
      name: 'Forest',
      headerGradient: [Color(0xFF047857), Color(0xFF059669), Color(0xFF0D9488)],
      cardGradient: [Color(0xFF059669), Color(0xFF0D9488)],
    ),
    // 4 — Rose
    DashboardColorScheme(
      name: 'Rose',
      headerGradient: [Color(0xFFBE185D), Color(0xFFDB2777), Color(0xFFC026D3)],
      cardGradient: [Color(0xFFDB2777), Color(0xFFC026D3)],
    ),
    // 5 — Midnight
    DashboardColorScheme(
      name: 'Midnight',
      headerGradient: [Color(0xFF1E3A8A), Color(0xFF1D4ED8), Color(0xFF2563EB)],
      cardGradient: [Color(0xFF1D4ED8), Color(0xFF2563EB)],
    ),
    // 6 — Aurora
    DashboardColorScheme(
      name: 'Aurora',
      headerGradient: [Color(0xFF6D28D9), Color(0xFF7C3AED), Color(0xFF0891B2)],
      cardGradient: [Color(0xFF7C3AED), Color(0xFF0891B2)],
    ),
    // 7 — Crimson
    DashboardColorScheme(
      name: 'Crimson',
      headerGradient: [Color(0xFF991B1B), Color(0xFFB91C1C), Color(0xFF9F1239)],
      cardGradient: [Color(0xFFB91C1C), Color(0xFF9F1239)],
    ),
    // 8 — Golden
    DashboardColorScheme(
      name: 'Golden',
      headerGradient: [Color(0xFFB45309), Color(0xFFD97706), Color(0xFFF59E0B)],
      cardGradient: [Color(0xFFD97706), Color(0xFFF59E0B)],
    ),
    // 9 — Slate
    DashboardColorScheme(
      name: 'Slate',
      headerGradient: [Color(0xFF334155), Color(0xFF475569), Color(0xFF64748B)],
      cardGradient: [Color(0xFF475569), Color(0xFF64748B)],
    ),
  ];
}