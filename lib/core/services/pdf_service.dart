import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../config/app_config.dart';

class PdfResult {
  final File? file;
  final int? sizeBytes;
  final String? error;
  final bool compressed;

  const PdfResult({this.file, this.sizeBytes, this.error, this.compressed = false});

  bool get isSuccess => file != null && error == null;
}

class PdfService {
  static Future<PdfResult> pickAndValidatePdf() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) {
        return const PdfResult(error: 'No file selected.');
      }

      final pickedFile = result.files.first;
      if (pickedFile.path == null) {
        return const PdfResult(error: 'Could not access file path.');
      }

      final file = File(pickedFile.path!);
      final sizeBytes = await file.length();

      if (sizeBytes <= AppConfig.maxPdfSizeBytes) {
        return PdfResult(file: file, sizeBytes: sizeBytes);
      }

      // Attempt compression via re-save to app documents directory
      final compressed = await _compressPdf(file);
      if (compressed == null) {
        return const PdfResult(
          error:
              'Unable to compress below ${AppConfig.maxPdfSizeMB} MB.\nPlease select a smaller PDF.',
        );
      }

      final compressedSize = await compressed.length();
      if (compressedSize > AppConfig.maxPdfSizeBytes) {
        await compressed.delete();
        return const PdfResult(
          error:
              'Unable to compress below ${AppConfig.maxPdfSizeMB} MB.\nPlease select a smaller PDF.',
        );
      }

      return PdfResult(file: compressed, sizeBytes: compressedSize, compressed: true);
    } catch (e) {
      return PdfResult(error: 'Error picking PDF: $e');
    }
  }

  // Basic compression via file copy — real compression requires a native PDF library
  static Future<File?> _compressPdf(File source) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final destPath = path.join(
        dir.path,
        'compressed_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );
      final dest = await source.copy(destPath);
      return dest;
    } catch (_) {
      return null;
    }
  }

  static Future<File> savePdfToAppStorage(File pdf, String fileName) async {
    final dir = await getApplicationDocumentsDirectory();
    final docsDir = Directory(path.join(dir.path, 'documents'));
    if (!await docsDir.exists()) {
      await docsDir.create(recursive: true);
    }

    final safeName = fileName.replaceAll(RegExp(r'[^\w\s\-.]'), '_');
    final destPath = path.join(
      docsDir.path,
      '${DateTime.now().millisecondsSinceEpoch}_$safeName',
    );

    return pdf.copy(destPath);
  }

  static Future<void> deletePdf(String filePath) async {
    final file = File(filePath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}
