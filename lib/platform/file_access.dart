import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// A file the user picked from phone storage.
class PickedFile {
  PickedFile(this.name, this._file);

  final String name;
  final PlatformFile _file;

  /// Streams the file into [target] (works for content:// files on Android).
  Future<void> copyTo(File target) async {
    final sink = target.openWrite();
    await sink.addStream(_file.readAsByteStream());
    await sink.close();
  }

  Future<Uint8List> readAsBytes() => _file.readAsBytes();
}

/// Opening and saving files outside the app (system file dialogs).
class FileAccess {
  const FileAccess._();

  static Future<PickedFile?> pickBook() => _pick(['epub', 'txt', 'pdf']);

  static Future<PickedFile?> pickBackup() => _pick(['zip']);

  /// A vocabulary list: CSV, or tab-separated text.
  static Future<PickedFile?> pickVocabList() => _pick(['csv', 'tsv', 'txt']);

  static Future<PickedFile?> _pick(List<String> extensions) async {
    final file = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: extensions);
    return file == null ? null : PickedFile(file.name, file);
  }

  /// Lets the user choose where to save [bytes]. Returns false if cancelled.
  static Future<bool> save(String fileName, Uint8List bytes, {String mimeType = 'application/zip'}) async {
    final uri = await FilePicker.saveFile(fileName: fileName, bytes: bytes, mimeType: mimeType);
    return uri != null;
  }
}
