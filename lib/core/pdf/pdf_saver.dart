import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';

class PdfSaver {
  PdfSaver._();

  static Future<String> saveToDownloads(
    Uint8List bytes,
    String fileName,
  ) async {
    Directory? dir;
    try {
      dir = await getDownloadsDirectory();
    } catch (_) {
      dir = null;
    }
    dir ??= await getApplicationDocumentsDirectory();

    final safeName = fileName.endsWith('.pdf') ? fileName : '$fileName.pdf';
    final file = File('${dir.path}${Platform.pathSeparator}$safeName');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  static Future<void> share(Uint8List bytes, String fileName) async {
    final safeName = fileName.endsWith('.pdf') ? fileName : '$fileName.pdf';
    await Printing.sharePdf(bytes: bytes, filename: safeName);
  }
}
