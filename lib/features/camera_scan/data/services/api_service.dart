/// API服务
/// 
/// 用于处理与后端服务器的通信，包括图片上传、OCR识别和文本分析
import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // 后端API基础URL
  static const String _baseUrl = 'http://192.168.0.101:8080/api';

  // 上传图片
  static Future<Map<String, dynamic>> uploadImage(File imageFile) async {
    try {
      final uri = Uri.parse('$_baseUrl/scan/upload');
      final request = http.MultipartRequest('POST', uri);

      // 添加图片文件
      final fileName = imageFile.path.split('/').last;
      final multipartFile = await http.MultipartFile.fromPath(
        'file',
        imageFile.path,
        filename: fileName,
      );
      request.files.add(multipartFile);

      // 发送请求
      final response = await request.send();

      // 检查响应状态
      if (response.statusCode == 200) {
        final responseData = await response.stream.toBytes();
        final responseString = String.fromCharCodes(responseData);
        final jsonResponse = json.decode(responseString);
        return jsonResponse;
      } else {
        throw Exception('上传失败: ${response.statusCode}');
      }
    } catch (e) {
      print('上传图片失败: $e');
      throw Exception('上传图片失败，请检查网络连接');
    }
  }

  // 进行OCR识别
  static Future<Map<String, dynamic>> performOcr(String imageId) async {
    try {
      final uri = Uri.parse('$_baseUrl/scan/ocr');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'image_id': imageId}),
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        return jsonResponse;
      } else {
        throw Exception('OCR识别失败: ${response.statusCode}');
      }
    } catch (e) {
      print('OCR识别失败: $e');
      throw Exception('OCR识别失败，请重试');
    }
  }

  // 分析文本，提取高频词汇
  static Future<Map<String, dynamic>> analyzeText(String text, {int limit = 20}) async {
    try {
      final uri = Uri.parse('$_baseUrl/scan/analyze');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'text': text, 'limit': limit}),
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        return jsonResponse;
      } else {
        throw Exception('文本分析失败: ${response.statusCode}');
      }
    } catch (e) {
      print('文本分析失败: $e');
      throw Exception('文本分析失败，请重试');
    }
  }

  // 统一扫描接口（一步完成上传、OCR和分析）
  static Future<Map<String, dynamic>> scanImage(File imageFile) async {
    try {
      final uri = Uri.parse('$_baseUrl/scan');
      final request = http.MultipartRequest('POST', uri);

      // 添加图片文件
      final fileName = imageFile.path.split('/').last;
      final multipartFile = await http.MultipartFile.fromPath(
        'file',
        imageFile.path,
        filename: fileName,
      );
      request.files.add(multipartFile);

      // 发送请求
      final response = await request.send();

      // 检查响应状态
      if (response.statusCode == 200) {
        final responseData = await response.stream.toBytes();
        final responseString = String.fromCharCodes(responseData);
        final jsonResponse = json.decode(responseString);
        return jsonResponse;
      } else {
        throw Exception('扫描失败: ${response.statusCode}');
      }
    } catch (e) {
      print('扫描失败: $e');
      throw Exception('扫描失败，请检查网络连接');
    }
  }
}
