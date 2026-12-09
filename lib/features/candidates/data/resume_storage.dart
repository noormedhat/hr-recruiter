import 'dart:io';
import 'dart:math';

import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

Uri? resumeLink(String value) {
  final uri = Uri.tryParse(value.trim());
  if (uri == null ||
      !['http', 'https'].contains(uri.scheme) ||
      uri.host.isEmpty) {
    return null;
  }
  return uri;
}

class ResumeStorage {
  Future<File> backupFile(String name) => _file(name);

  Future<File> _file(String name) async {
    if (!RegExp(r'^[a-z0-9]+\.pdf$').hasMatch(name)) {
      throw ArgumentError.value(name, 'name');
    }
    final root = await getApplicationDocumentsDirectory();
    final directory = Directory('${root.path}/resumes');
    await directory.create(recursive: true);
    return File('${directory.path}/$name');
  }

  Future<String> importPdf(String path) async {
    final source = File(path);
    final reader = await source.open();
    try {
      final header = await reader.read(5);
      if (String.fromCharCodes(header) != '%PDF-') {
        throw const FormatException('Choose a valid PDF file.');
      }
    } finally {
      await reader.close();
    }
    final random = Random.secure();
    final name =
        '${List.generate(24, (_) => random.nextInt(16).toRadixString(16)).join()}.pdf';
    final target = await _file(name);
    try {
      await source.copy(target.path);
      return name;
    } catch (_) {
      await remove(name);
      rethrow;
    }
  }

  Future<String> importPdfBytes(List<int> bytes) async {
    if (bytes.length < 5 || String.fromCharCodes(bytes.take(5)) != '%PDF-') {
      throw const FormatException('A resume in this backup is not a PDF.');
    }
    final random = Random.secure();
    final name =
        '${List.generate(24, (_) => random.nextInt(16).toRadixString(16)).join()}.pdf';
    final target = await _file(name);
    try {
      await target.writeAsBytes(bytes, flush: true);
      return name;
    } catch (_) {
      await remove(name);
      rethrow;
    }
  }

  Future<void> remove(String? name) async {
    if (name == null) return;
    try {
      final file = await _file(name);
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      // A cleanup failure must not invalidate the saved candidate.
    }
  }

  Future<bool> open({String? file, String? link}) async {
    if (file != null) {
      final local = await _file(file);
      if (!await local.exists()) return false;
      final result = await OpenFilex.open(local.path, type: 'application/pdf');
      return result.type == ResultType.done;
    }
    final uri = link == null ? null : resumeLink(link);
    return uri != null &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
