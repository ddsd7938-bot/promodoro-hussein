import 'dart:typed_data';

Future<String> saveLocalImageBytes(String filename, Uint8List bytes) async => '';

Future<Uint8List?> readLocalImageBytes(String path) async => null;

bool localFileExists(String path) => false;

Future<String> saveLocalAudioFile({
  required String filename,
  Uint8List? bytes,
  String? sourcePath,
}) async =>
    '';

Future<void> deleteLocalFile(String path) async {}
