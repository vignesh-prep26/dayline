import 'dart:io';

import 'package:path_provider/path_provider.dart';

Future<File> _dataFile() async {
  final dir = await getApplicationDocumentsDirectory();
  return File('${dir.path}/dayline.json');
}

Future<String?> readData() async {
  try {
    final f = await _dataFile();
    if (await f.exists()) return await f.readAsString();
  } catch (_) {
    // First run or unreadable file: start empty.
  }
  return null;
}

Future<void> writeData(String data) async {
  try {
    final f = await _dataFile();
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(data, flush: true);
    await tmp.rename(f.path);
  } catch (_) {
    // Keep the app usable even if the write fails.
  }
}

/// Writes an export file and returns its path, or null on failure.
Future<String?> saveExportFile(String name, String content) async {
  try {
    final dir = await getTemporaryDirectory();
    final f = File('${dir.path}/$name');
    await f.writeAsString(content, flush: true);
    return f.path;
  } catch (_) {
    return null;
  }
}
