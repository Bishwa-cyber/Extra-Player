import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
class SecureStorageService {
  static const _secureStorage = FlutterSecureStorage();
  static const _encryptionKeyStorageKey = 'hive_encryption_key';
  static Future<Uint8List> getEncryptionKey() async {
    String? keyString = await _secureStorage.read(key: _encryptionKeyStorageKey);
    if (keyString == null) {
      final key = Hive.generateSecureKey();
      final encodedKey = base64UrlEncode(key);
      await _secureStorage.write(key: _encryptionKeyStorageKey, value: encodedKey);
      return Uint8List.fromList(key);
    } else {
      return base64Url.decode(keyString);
    }
  }
}