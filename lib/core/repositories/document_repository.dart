import 'package:uuid/uuid.dart';
import '../models/document_model.dart';
import '../models/enums.dart';
import '../services/hive_service.dart';
import '../services/pdf_service.dart';

class DocumentRepository {
  static const _uuid = Uuid();

  List<DocumentModel> getAll(String userId) {
    return HiveService.documentsBox.values
        .where((d) => d.userId == userId && !d.isDeleted)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  DocumentModel? getById(String id) => HiveService.documentsBox.get(id);

  Future<DocumentModel> create({
    required String userId,
    required String fileName,
    required DocumentType documentType,
    required String localPath,
    required int fileSizeBytes,
    String? cloudUrl,
    DocumentStorageMode storageMode = DocumentStorageMode.localAndCloud,
    String? jobId,
    String? notes,
  }) async {
    final doc = DocumentModel(
      id: _uuid.v4(),
      userId: userId,
      fileName: fileName,
      documentType: documentType,
      localPath: localPath,
      cloudUrl: cloudUrl,
      storageMode: storageMode,
      fileSizeBytes: fileSizeBytes,
      jobId: jobId,
      notes: notes,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await HiveService.documentsBox.put(doc.id, doc);
    return doc;
  }

  Future<void> delete(String id) async {
    final doc = HiveService.documentsBox.get(id);
    if (doc == null) return;
    doc.isDeleted = true;
    doc.updatedAt = DateTime.now();
    await HiveService.documentsBox.put(id, doc);
    await PdfService.deletePdf(doc.localPath);
  }
}
