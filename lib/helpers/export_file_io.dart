import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';

Future<String> saveCsvFile(String fileName, String csvContent) async {
  File savedFile;

  if (!kIsWeb && Platform.isAndroid) {
    try {
      final downloadDir = Directory('/storage/emulated/0/Download');
      if (!await downloadDir.exists()) {
        await downloadDir.create(recursive: true);
      }
      savedFile = File('${downloadDir.path}/$fileName');
      await savedFile.writeAsString(csvContent, flush: true);
      return savedFile.path;
    } catch (_) {
      final externalDir = await getExternalStorageDirectory();
      if (externalDir != null) {
        savedFile = File('${externalDir.path}/$fileName');
        await savedFile.writeAsString(csvContent, flush: true);
        return savedFile.path;
      }
    }
  }

  final directory = await getApplicationDocumentsDirectory();
  savedFile = File('${directory.path}/$fileName');
  await savedFile.writeAsString(csvContent, flush: true);
  return savedFile.path;
}
