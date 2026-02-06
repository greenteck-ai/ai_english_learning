/// 图片压缩服务
/// 
/// 用于压缩图片，减小上传体积
import 'dart:io';
import 'dart:async';
import 'package:image/image.dart' as img;

class ImageCompressionService {
  // 压缩图片
  static Future<File> compressImage(File imageFile, {
    int quality = 70,
    int maxWidth = 1920,
    int maxHeight = 1080,
  }) async {
    try {
      // 读取图片文件
      final bytes = await imageFile.readAsBytes();
      final image = img.decodeImage(bytes);

      if (image == null) {
        throw Exception('无法读取图片');
      }

      // 计算新的尺寸
      int newWidth = image.width;
      int newHeight = image.height;

      if (image.width > maxWidth || image.height > maxHeight) {
        final widthRatio = maxWidth / image.width;
        final heightRatio = maxHeight / image.height;
        final ratio = widthRatio < heightRatio ? widthRatio : heightRatio;

        newWidth = (image.width * ratio).round();
        newHeight = (image.height * ratio).round();
      }

      // 调整图片尺寸
      final resizedImage = img.copyResize(
        image,
        width: newWidth,
        height: newHeight,
      );

      // 压缩图片
      final compressedBytes = img.encodeJpg(resizedImage, quality: quality);

      // 创建临时文件
      final tempDir = Directory.systemTemp;
      final tempFile = File('${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg');
      await tempFile.writeAsBytes(compressedBytes);

      print('图片压缩完成: ${imageFile.lengthSync()} bytes -> ${tempFile.lengthSync()} bytes');

      return tempFile;
    } catch (e) {
      print('图片压缩失败: $e');
      // 如果压缩失败，返回原始图片
      return imageFile;
    }
  }

  // 获取图片信息
  static Future<Map<String, dynamic>> getImageInfo(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final image = img.decodeImage(bytes);

      if (image == null) {
        throw Exception('无法读取图片');
      }

      return {
        'width': image.width,
        'height': image.height,
        'size': imageFile.lengthSync(),
        'format': 'jpg',
      };
    } catch (e) {
      print('获取图片信息失败: $e');
      return {
        'width': 0,
        'height': 0,
        'size': imageFile.lengthSync(),
        'format': 'unknown',
      };
    }
  }
}
