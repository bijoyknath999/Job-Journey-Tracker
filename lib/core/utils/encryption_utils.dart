import 'dart:math';
import 'dart:convert';
import 'package:encrypt/encrypt.dart';
import '../services/secure_storage_service.dart';

class EncryptionUtils {
  static Key? _key;
  static IV? _iv;

  static Future<void> init() async {
    String? storedKey = await SecureStorageService.getEncryptionKey();

    if (storedKey == null) {
      final random = Random.secure();
      final keyBytes = List<int>.generate(32, (_) => random.nextInt(256));
      storedKey = base64Encode(keyBytes);
      await SecureStorageService.saveEncryptionKey(storedKey);
    }

    final keyBytes = base64Decode(storedKey);
    _key = Key(keyBytes);
    _iv = IV.fromSecureRandom(16);
  }

  static String encrypt(String plainText) {
    if (_key == null) throw StateError('EncryptionUtils not initialized');
    final encrypter = Encrypter(AES(_key!));
    final iv = IV.fromSecureRandom(16);
    final encrypted = encrypter.encrypt(plainText, iv: iv);
    // Prepend IV to cipher text so we can decrypt later
    return '${base64Encode(iv.bytes)}:${encrypted.base64}';
  }

  static String decrypt(String cipherText) {
    if (_key == null) throw StateError('EncryptionUtils not initialized');
    final parts = cipherText.split(':');
    if (parts.length != 2) throw ArgumentError('Invalid cipher text format');
    final iv = IV(base64Decode(parts[0]));
    final encrypter = Encrypter(AES(_key!));
    return encrypter.decrypt64(parts[1], iv: iv);
  }
}
