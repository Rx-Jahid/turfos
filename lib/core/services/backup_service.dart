import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'firebase_service.dart';

class BackupResult {
  final String filePath;
  final String fileName;
  final String folderPath;
  final int totalRecords;

  const BackupResult({
    required this.filePath,
    required this.fileName,
    required this.folderPath,
    required this.totalRecords,
  });
}

class BackupService {
  BackupService._();

  static const String folderName = 'SBBTurfZone_Backups';

  static const List<String> _collections = [
    FirebaseService.bookingsCollection,
    FirebaseService.accountsCollection,
    FirebaseService.customersCollection,
    FirebaseService.usersCollection,
    FirebaseService.rewardsCollection,
    FirebaseService.notificationsCollection,
    FirebaseService.configCollection,
  ];

  static String buildFileName(DateTime timestamp) {
    final formatted = DateFormat('yyyy-MM-dd_HH-mm').format(timestamp);
    return 'sbb_turf_backup_$formatted.json';
  }

  /// Recursively converts Firestore types (Timestamp, GeoPoint, etc.) to
  /// JSON-serializable values.
  static dynamic sanitizeValue(dynamic value) {
    if (value is Timestamp) {
      return value.toDate().toIso8601String();
    }
    if (value is DateTime) {
      return value.toIso8601String();
    }
    if (value is GeoPoint) {
      return {'latitude': value.latitude, 'longitude': value.longitude};
    }
    if (value is DocumentReference) {
      return value.path;
    }
    if (value is List) {
      return value.map(sanitizeValue).toList();
    }
    if (value is Map) {
      return value.map(
        (k, v) => MapEntry(k.toString(), sanitizeValue(v)),
      );
    }
    return value;
  }

  static Future<Directory> _resolveBackupDirectory({
    Directory? overrideBaseDir,
  }) async {
    if (overrideBaseDir != null) {
      final dir = Directory('${overrideBaseDir.path}/$folderName');
      await dir.create(recursive: true);
      return dir;
    }

    if (Platform.isAndroid) {
      final downloadDir = Directory('/storage/emulated/0/Download/$folderName');
      try {
        await downloadDir.create(recursive: true);
        // Verify write access with a probe
        final probe = File('${downloadDir.path}/.probe');
        await probe.writeAsString('ok');
        await probe.delete();
        return downloadDir;
      } catch (_) {
        // Fallback to app-specific external/documents folder on scoped storage
        final extDir = await getExternalStorageDirectory();
        final base = extDir ?? await getApplicationDocumentsDirectory();
        final fallback = Directory('${base.path}/$folderName');
        await fallback.create(recursive: true);
        return fallback;
      }
    }

    final downloads = await getDownloadsDirectory();
    final base = downloads ?? await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/$folderName');
    await dir.create(recursive: true);
    return dir;
  }

  /// Exports all Firestore collections to a dated JSON file inside
  /// `SBBTurfZone_Backups/`.
  static Future<BackupResult> createLocalBackup({
    Directory? overrideBaseDir,
    DateTime? now,
  }) async {
    final timestamp = now ?? DateTime.now();
    final fileName = buildFileName(timestamp);
    final Map<String, List<Map<String, dynamic>>> exportedCollections = {};
    int totalRecords = 0;

    if (FirebaseService.isConfigured) {
      for (final collectionName in _collections) {
        final snap =
            await FirebaseService.firestore.collection(collectionName).get();
        final docs = snap.docs.map((doc) {
          final data = sanitizeValue(doc.data()) as Map<String, dynamic>;
          return {
            'id': doc.id,
            ...data,
          };
        }).toList();
        exportedCollections[collectionName] = docs;
        totalRecords += docs.length;
      }
    } else {
      for (final collectionName in _collections) {
        exportedCollections[collectionName] = [];
      }
    }

    final payload = {
      'app': 'Sabdi Bhai Bhai Turf Zone',
      'exportedAt': timestamp.toIso8601String(),
      'totalRecords': totalRecords,
      'collections': exportedCollections,
    };

    final jsonString = const JsonEncoder.withIndent('  ').convert(payload);
    final dir = await _resolveBackupDirectory(overrideBaseDir: overrideBaseDir);
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(jsonString, flush: true);

    return BackupResult(
      filePath: file.path,
      fileName: fileName,
      folderPath: dir.path,
      totalRecords: totalRecords,
    );
  }

  /// Opens the system share sheet (including WhatsApp) with the backup file.
  static Future<void> shareBackupFile(BackupResult result) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(result.filePath)],
        text:
            'Sabdi Bhai Bhai Turf Zone ব্যাকআপ\nফাইল: ${result.fileName}\nমোট রেকর্ড: ${result.totalRecords}',
      ),
    );
  }
}
