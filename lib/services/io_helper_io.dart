import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';

Future<String> saveLocalImageBytes(String filename, Uint8List bytes) async {
  final dir = await getApplicationDocumentsDirectory();
  final file = File('${dir.path}/$filename');
  await file.writeAsBytes(bytes);
  return file.path;
}

Future<Uint8List?> readLocalImageBytes(String path) async {
  if (path.isEmpty) return null;
  final file = File(path);
  if (await file.exists()) {
    return file.readAsBytes();
  }
  return null;
}

bool localFileExists(String path) {
  if (path.isEmpty) return false;
  return File(path).existsSync();
}

Future<String> saveLocalAudioFile({
  required String filename,
  Uint8List? bytes,
  String? sourcePath,
}) async {
  final dir = await getApplicationDocumentsDirectory();
  final audioDir = Directory('${dir.path}/custom_audio');
  if (!await audioDir.exists()) {
    await audioDir.create(recursive: true);
  }
  final target = File('${audioDir.path}/$filename');
  if (bytes != null && bytes.isNotEmpty) {
    await target.writeAsBytes(bytes);
    return target.path;
  }
  if (sourcePath != null && sourcePath.isNotEmpty) {
    final src = File(sourcePath);
    if (await src.exists()) {
      await src.copy(target.path);
      return target.path;
    }
  }
  return '';
}

Future<void> deleteLocalFile(String path) async {
  if (path.isEmpty) return;
  try {
    final f = File(path);
    if (await f.exists()) {
      await f.delete();
    }
  } catch (_) {}
}
