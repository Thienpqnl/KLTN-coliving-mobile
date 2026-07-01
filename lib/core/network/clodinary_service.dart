// core/services/cloudinary_service.dart
import 'dart:io';
import 'package:dio/dio.dart';

class CloudinaryService {
  static const String _cloudName = "dtfs1ppk7";
  static const String _uploadPreset = "thien1";

  final Dio _dio = Dio();

  Future<String> uploadImage(File imageFile) async {
    try {
      String fileName = imageFile.path.split('/').last;

      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(
          imageFile.path,
          filename: fileName,
        ),
        "upload_preset": _uploadPreset,
      });

      final response = await _dio.post(
        "https://api.cloudinary.com/v1_1/$_cloudName/image/upload",
        data: formData,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data['secure_url'] as String;
      } else {
        throw Exception("Không thể upload ảnh lên Cloudinary");
      }
    } catch (e) {
      throw Exception("Lỗi khi kết nối tới Cloudinary: $e");
    }
  }

  Future<List<String>> uploadMultipleImages(List<File> imageFiles) async {
    if (imageFiles.isEmpty) return [];
    final uploadFutures = imageFiles.map((file) => uploadImage(file)).toList();
    final urls = await Future.wait(uploadFutures);
    return urls;
  }
}
