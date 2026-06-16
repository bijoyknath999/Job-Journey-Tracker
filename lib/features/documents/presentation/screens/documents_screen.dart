import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/document_model.dart';
import '../../../../core/models/enums.dart';
import '../../../../core/repositories/document_repository.dart';
import '../../../../core/services/pdf_service.dart';
import '../../../../core/services/hive_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/app_date_utils.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';

final documentsProvider = Provider<List<DocumentModel>>((ref) {
  ref.watch(dataRefreshProvider);
  final userId = ref.watch(authStateProvider).user?.id;
  if (userId == null) return [];
  return DocumentRepository().getAll(userId);
});

class DocumentsScreen extends ConsumerWidget {
  const DocumentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final docs = ref.watch(documentsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Documents')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _uploadDocument(context, ref),
        icon: const Icon(Icons.upload_file_rounded),
        label: const Text('Upload PDF'),
      ),
      body: docs.isEmpty
          ? const EmptyState(
              icon: Icons.folder_open_rounded,
              title: 'No documents',
              subtitle: 'Upload your resume, CV, cover letters and certificates',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: docs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) => _DocumentCard(document: docs[i]),
            ),
    );
  }

  Future<void> _uploadDocument(BuildContext context, WidgetRef ref) async {
    final result = await PdfService.pickAndValidatePdf();
    if (!result.isSuccess) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.error ?? 'Error uploading PDF'),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }

    if (!context.mounted) return;

    final typeResult = await showDialog<DocumentType>(
      context: context,
      builder: (_) => _DocumentTypeDialog(),
    );
    if (typeResult == null || !context.mounted) return;

    final userId = ref.read(authStateProvider).user?.id ?? '';
    final savedFile =
        await PdfService.savePdfToAppStorage(result.file!, result.file!.path.split('/').last);

    await DocumentRepository().create(
      userId: userId,
      fileName: result.file!.path.split('/').last,
      documentType: typeResult,
      localPath: savedFile.path,
      fileSizeBytes: result.sizeBytes ?? 0,
    );

    if (context.mounted) {
      ref.read(dataRefreshProvider.notifier).state++;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.compressed
                ? 'PDF compressed and uploaded!'
                : 'PDF uploaded successfully!',
          ),
        ),
      );
    }
  }
}

class _DocumentTypeDialog extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Document Type'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: DocumentType.values
            .map(
              (type) => ListTile(
                title: Text(type.label),
                onTap: () => Navigator.pop(context, type),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _DocumentCard extends StatelessWidget {
  final DocumentModel document;

  const _DocumentCard({required this.document});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.error.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.picture_as_pdf_rounded, color: AppColors.error),
        ),
        title: Text(document.fileName, style: AppTextStyles.titleMedium),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              document.documentType.label,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.grey500),
            ),
            Text(
              '${PdfService.formatFileSize(document.fileSizeBytes)} • ${AppDateUtils.formatDate(document.createdAt)}',
              style: AppTextStyles.caption.copyWith(color: AppColors.grey400),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (action) async {
            if (action == 'delete') {
              await DocumentRepository().delete(document.id);
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
      ),
    );
  }
}
