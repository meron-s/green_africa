import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

/// Builds multipart parts from [XFile] using bytes (required for Flutter Web).
Future<MultipartFile> multipartFileFromXFile(XFile file) async {
  final bytes = await file.readAsBytes();
  var filename = file.name.trim();
  if (filename.isEmpty) {
    final mime = file.mimeType ?? '';
    final ext = mime.contains('png')
        ? 'png'
        : mime.contains('webp')
            ? 'webp'
            : 'jpg';
    filename = 'upload_${DateTime.now().millisecondsSinceEpoch}.$ext';
  }
  return MultipartFile.fromBytes(bytes, filename: filename);
}
