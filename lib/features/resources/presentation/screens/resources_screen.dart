import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/favorite_link_model.dart';
import '../../../../core/services/hive_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';

final favoritesProvider = Provider<List<FavoriteLinkModel>>((ref) {
  final userId = ref.watch(authStateProvider).user?.id;
  if (userId == null) return [];
  return HiveService.favoritesBox.values
      .where((f) => f.userId == userId && !f.isDeleted)
      .toList();
});

class ResourcesScreen extends ConsumerWidget {
  const ResourcesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Resources'),
          bottom: const TabBar(tabs: [Tab(text: 'Favorites'), Tab(text: 'Categories')]),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showAddLinkDialog(context, ref),
          icon: const Icon(Icons.add_link_rounded),
          label: const Text('Add Link'),
        ),
        body: TabBarView(
          children: [
            _FavoritesTab(favorites: favorites),
            _CategoriesTab(),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddLinkDialog(BuildContext context, WidgetRef ref) async {
    final titleCtrl = TextEditingController();
    final urlCtrl = TextEditingController();
    String? selectedCategory;

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Favorite Link'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Title *'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: urlCtrl,
              decoration: const InputDecoration(labelText: 'URL *'),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: selectedCategory,
              hint: const Text('Category'),
              items: AppConstants.resourceCategories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => selectedCategory = v,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titleCtrl.text.isEmpty || urlCtrl.text.isEmpty) return;
              final userId = ref.read(authStateProvider).user?.id ?? '';
              final link = FavoriteLinkModel(
                id: const Uuid().v4(),
                userId: userId,
                title: titleCtrl.text.trim(),
                url: urlCtrl.text.trim(),
                category: selectedCategory,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              );
              await HiveService.favoritesBox.put(link.id, link);
              if (ctx.mounted) Navigator.pop(ctx, true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    titleCtrl.dispose();
    urlCtrl.dispose();
  }
}

class _FavoritesTab extends StatelessWidget {
  final List<FavoriteLinkModel> favorites;

  const _FavoritesTab({required this.favorites});

  @override
  Widget build(BuildContext context) {
    if (favorites.isEmpty) {
      return const EmptyState(
        icon: Icons.link_rounded,
        title: 'No saved links',
        subtitle: 'Save useful job-related links for quick access',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: favorites.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        final link = favorites[i];
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.primary.withOpacity(0.1),
              child: const Icon(Icons.link_rounded, color: AppColors.primary, size: 20),
            ),
            title: Text(link.title, style: AppTextStyles.titleMedium),
            subtitle: Text(link.url, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodySmall),
            trailing: IconButton(
              icon: const Icon(Icons.open_in_new_rounded),
              onPressed: () => launchUrl(Uri.parse(link.url)),
            ),
            onTap: () => launchUrl(Uri.parse(link.url)),
          ),
        );
      },
    );
  }
}

class _CategoriesTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: AppConstants.resourceCategories.length,
      itemBuilder: (_, i) {
        final category = AppConstants.resourceCategories[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.primary.withOpacity(0.1),
              child: Icon(
                _categoryIcon(category),
                color: AppColors.primary,
                size: 20,
              ),
            ),
            title: Text(category, style: AppTextStyles.titleMedium),
            trailing: const Icon(Icons.chevron_right_rounded),
          ),
        );
      },
    );
  }

  IconData _categoryIcon(String category) {
    if (category.contains('Government')) return Icons.account_balance_rounded;
    if (category.contains('Bank')) return Icons.account_balance_wallet_rounded;
    if (category.contains('Remote')) return Icons.home_work_rounded;
    if (category.contains('Scholarship')) return Icons.school_rounded;
    if (category.contains('Interview')) return Icons.people_rounded;
    if (category.contains('CV')) return Icons.description_rounded;
    return Icons.category_rounded;
  }
}
