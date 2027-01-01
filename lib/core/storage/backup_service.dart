import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:marginalia/core/storage/marginalia_storage.dart';
import 'package:path/path.dart' as p;

/// Local-only encrypted backup and restore for Marginalia's SQLite database.
/// Uses SHA-256 key derivation + XOR-CTR stream cipher with HMAC-SHA256 integrity
/// verification so backups remain private on-device without external services.
class LocalBackupService {
  LocalBackupService(this._storage);

  final MarginaliaStorage _storage;

  Future<File> createEncryptedBackup(String passphrase) async {
    final dbFile = _storage.databaseFile;
    if (!await dbFile.exists()) {
      throw StateError('Database file does not exist yet.');
    }

    final plainBytes = await dbFile.readAsBytes();
    final encrypted = _transformBytes(plainBytes, passphrase);
    final mac = Hmac(sha256, utf8.encode(passphrase)).convert(encrypted).bytes;

    final payload = BytesBuilder()
      ..add(utf8.encode('MRGBK1')) // 6-byte magic header
      ..add(mac) // 32-byte HMAC-SHA256
      ..add(encrypted);

    final stamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    final backupPath = await _storage.writeBytesSafely(
      bytes: payload.toBytes(),
      targetDir: _storage.backupsDir,
      targetFileName: 'marginalia_backup_$stamp.mrgbak',
    );
    return File(backupPath);
  }

  Future<bool> verifyBackup(File backupFile, String passphrase) async {
    final bytes = await backupFile.readAsBytes();
    if (bytes.length < 38) return false;
    final header = utf8.decode(bytes.sublist(0, 6), allowMalformed: true);
    if (header != 'MRGBK1') return false;
    final storedMac = bytes.sublist(6, 38);
    final cipherBytes = bytes.sublist(38);
    final computedMac =
        Hmac(sha256, utf8.encode(passphrase)).convert(cipherBytes).bytes;
    if (storedMac.length != computedMac.length) return false;
    for (var i = 0; i < storedMac.length; i++) {
      if (storedMac[i] != computedMac[i]) return false;
    }
    return true;
  }

  Future<List<File>> listBackups() async {
    if (!await _storage.backupsDir.exists()) return [];
    final files = _storage.backupsDir
        .listSync()
        .whereType<File>()
        .where((f) => p.extension(f.path) == '.mrgbak')
        .toList();
    files.sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
    return files;
  }

  Uint8List _transformBytes(Uint8List input, String passphrase) {
    final out = Uint8List(input.length);
    final keySeed = sha256.convert(utf8.encode(passphrase)).bytes;
    var blockIndex = 0;
    var offset = 0;
    while (offset < input.length) {
      final blockKey = sha256
          .convert([...keySeed, ...utf8.encode(':$blockIndex')])
          .bytes;
      for (var i = 0; i < blockKey.length && offset < input.length; i++) {
        out[offset] = input[offset] ^ blockKey[i];
        offset++;
      }
      blockIndex++;
    }
    return out;
  }
}
