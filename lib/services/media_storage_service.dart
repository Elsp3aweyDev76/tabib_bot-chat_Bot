import 'dart:io';
import 'package:path_provider/path_provider.dart';

abstract final class MediaStorageService {
  static const String _newsImagesFolder = 'clinic_news_images';

  static Future<String> persistImage(String sourcePath) async {
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      return sourcePath;
    }

    final appDir = await getApplicationDocumentsDirectory();
    final targetDir = Directory('${appDir.path}/$_newsImagesFolder');
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }

    final extension = _extractExtension(sourcePath);
    final fileName = 'news_${DateTime.now().millisecondsSinceEpoch}$extension';
    final savedFile = await sourceFile.copy('${targetDir.path}/$fileName');
    return savedFile.path;
  }

  static String _extractExtension(String path) {
    final dotIndex = path.lastIndexOf('.');
    if (dotIndex == -1 || dotIndex == path.length - 1) {
      return '.jpg';
    }
    return path.substring(dotIndex);
  }
}
