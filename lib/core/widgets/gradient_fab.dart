import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/dashboard/presentation/providers/dashboard_color_provider.dart';

class GradientFab extends ConsumerWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  // gradient param kept for API compatibility but ignored — color is read from provider
  final List<Color> gradient;

  const GradientFab({
    super.key,
    required this.gradient,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = ref.watch(currentDashboardSchemeProvider).primaryColor;

    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.28),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      ),
    );
  }
}
