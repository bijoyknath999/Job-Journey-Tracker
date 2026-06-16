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

  static const List<DashboardColorScheme> presets = [
    DashboardColorScheme(
      name: 'Blue Purple',
      headerGradient: [Color(0xFF1E3A8A), Color(0xFF2563EB), Color(0xFF6D28D9)],
      cardGradient: [Color(0xFF2563EB), Color(0xFF6D28D9)],
    ),
    DashboardColorScheme(
      name: 'Ocean',
      headerGradient: [Color(0xFF0C4A6E), Color(0xFF0284C7), Color(0xFF0891B2)],
      cardGradient: [Color(0xFF0284C7), Color(0xFF0891B2)],
    ),
    DashboardColorScheme(
      name: 'Sunset',
      headerGradient: [Color(0xFF7C2D12), Color(0xFFEA580C), Color(0xFFD97706)],
      cardGradient: [Color(0xFFEA580C), Color(0xFFD97706)],
    ),
    DashboardColorScheme(
      name: 'Forest',
      headerGradient: [Color(0xFF14532D), Color(0xFF15803D), Color(0xFF065F46)],
      cardGradient: [Color(0xFF15803D), Color(0xFF059669)],
    ),
    DashboardColorScheme(
      name: 'Rose',
      headerGradient: [Color(0xFF881337), Color(0xFFBE185D), Color(0xFF9333EA)],
      cardGradient: [Color(0xFFBE185D), Color(0xFF9333EA)],
    ),
    DashboardColorScheme(
      name: 'Midnight',
      headerGradient: [Color(0xFF0F0C29), Color(0xFF302B63), Color(0xFF24243E)],
      cardGradient: [Color(0xFF302B63), Color(0xFF24243E)],
    ),
    DashboardColorScheme(
      name: 'Aurora',
      headerGradient: [Color(0xFF064E3B), Color(0xFF0D9488), Color(0xFF7C3AED)],
      cardGradient: [Color(0xFF0D9488), Color(0xFF7C3AED)],
    ),
    DashboardColorScheme(
      name: 'Crimson',
      headerGradient: [Color(0xFF7F1D1D), Color(0xFFDC2626), Color(0xFF9F1239)],
      cardGradient: [Color(0xFFDC2626), Color(0xFF9F1239)],
    ),
    DashboardColorScheme(
      name: 'Golden',
      headerGradient: [Color(0xFF78350F), Color(0xFFB45309), Color(0xFF92400E)],
      cardGradient: [Color(0xFFB45309), Color(0xFF92400E)],
    ),
    DashboardColorScheme(
      name: 'Slate',
      headerGradient: [Color(0xFF0F172A), Color(0xFF334155), Color(0xFF1E3A5F)],
      cardGradient: [Color(0xFF334155), Color(0xFF1E3A5F)],
    ),
  ];

  Color get primaryColor => headerGradient[1];
}