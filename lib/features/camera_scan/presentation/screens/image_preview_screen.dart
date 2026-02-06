/// 图片预览和处理页面
/// 
/// 用于预览拍摄的图片，提供裁剪、压缩等处理功能
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:ai_english_learning/features/camera_scan/data/services/api_service.dart';
import 'package:ai_english_learning/features/camera_scan/data/services/image_compression_service.dart';
import 'package:ai_english_learning/features/camera_scan/presentation/screens/analyze_result_screen.dart';

// 导入高频词汇模型
import 'package:ai_english_learning/features/camera_scan/presentation/screens/analyze_result_screen.dart' show HighFrequencyWord;

class ImagePreviewScreen extends StatefulWidget {
  final String imagePath;

  const ImagePreviewScreen({super.key, required this.imagePath});

  @override
  State<ImagePreviewScreen> createState() => _ImagePreviewScreenState();
}

class _ImagePreviewScreenState extends State<ImagePreviewScreen> {
  bool _isUploading = false;
  double _uploadProgress = 0.0;
  String _currentImagePath = '';
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _currentImagePath = widget.imagePath;
    _showGuideDialog();
  }

  // 显示操作引导对话框
  void _showGuideDialog() {
    // 延迟显示引导对话框，让用户先看到图片预览
    Future.delayed(const Duration(milliseconds: 500), () {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('操作指南'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('图片预览页面功能：'),
              const SizedBox(height: 8),
              Text(
                '• 裁剪：选择需要分析的区域\n• 上传分析：将图片上传到服务器进行分析\n• 重拍：返回相机页面重新拍摄',
                style: const TextStyle(
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '提示：上传分析过程中请保持网络连接稳定',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('我知道了'),
            ),
          ],
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('图片预览'),
        actions: [
          IconButton(
            onPressed: _isUploading ? null : _uploadImage,
            icon: _isUploading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.upload),
          ),
        ],
      ),
      body: Column(
        children: [
          // 图片预览
          Expanded(
            child: Center(
              child: Image.file(
                File(_currentImagePath),
                fit: BoxFit.contain,
              ),
            ),
          ),
          
          // 上传进度条
          if (_isUploading)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: 8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: Colors.grey[200],
                    ),
                    child: Stack(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 500),
                          width: MediaQuery.of(context).size.width * _uploadProgress,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _getUploadStatusText(),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${(_uploadProgress * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          
          // 操作按钮
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _isUploading ? null : _cropImage,
                  icon: const Icon(Icons.crop),
                  label: const Text('裁剪'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _isUploading ? null : _uploadImage,
                  icon: const Icon(Icons.upload),
                  label: const Text('上传分析'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.refresh),
                  label: const Text('重拍'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 裁剪图片
  Future<void> _cropImage() async {
    // TODO: 实现图片裁剪功能
    // 暂时禁用裁剪功能，以避免Web平台的兼容性问题
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('裁剪功能开发中...')),
    );
  }

  // 获取上传状态文本
  String _getUploadStatusText() {
    if (_uploadProgress < 0.3) {
      return '正在压缩图片...';
    } else if (_uploadProgress < 0.6) {
      return '正在上传图片...';
    } else if (_uploadProgress < 0.8) {
      return '正在识别文本...';
    } else {
      return '正在分析词汇...';
    }
  }

  // 上传图片
  Future<void> _uploadImage() async {
    try {
      setState(() {
        _isUploading = true;
        _uploadProgress = 0.0;
      });

      // 开始上传
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('正在压缩图片...')),
      );

      // 压缩图片
      final compressedImage = await ImageCompressionService.compressImage(
        File(_currentImagePath),
        quality: 70,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('正在扫描分析...')),
      );

      // 使用统一扫描接口（一步完成上传、OCR和分析）
      final scanResponse = await ApiService.scanImage(compressedImage);
      
      if (scanResponse['success']) {
        print('后端返回完整数据: $scanResponse');
        
        final data = scanResponse['data'];
        print('后端返回data字段: $data');
        
        // 尝试访问驼峰命名的字段（highFrequencyWords）
        var highFrequencyWords = data != null ? data['highFrequencyWords'] : null;
        print('后端返回highFrequencyWords: $highFrequencyWords');
        
        // 兼容处理：如果驼峰命名不存在，尝试下划线命名
        if (highFrequencyWords == null) {
          final highFrequencyWordsSnake = data != null ? data['high_frequency_words'] : null;
          print('后端返回high_frequency_words: $highFrequencyWordsSnake');
          if (highFrequencyWordsSnake != null) {
            print('使用下划线命名的high_frequency_words字段');
            highFrequencyWords = highFrequencyWordsSnake;
          }
        }
        
        if (highFrequencyWords == null || highFrequencyWords.isEmpty) {
          throw Exception('未提取到高频词汇，请重试');
        }
        
        print('扫描分析成功，提取到 ${highFrequencyWords.length} 个高频词汇');


        setState(() {
          _uploadProgress = 1.0;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('分析完成')),
        );

        // 转换后端返回的数据为前端模型
        final words = highFrequencyWords.map<HighFrequencyWord>((wordData) {
          return HighFrequencyWord(
            word: wordData['word'] ?? '',
            count: wordData['count'] ?? 0,
            frequency: wordData['frequency'] ?? 0.0,
            level: wordData['level'] ?? 'unknown',
            definition: wordData['definition'] ?? '',
            examples: wordData['examples'] != null ? List<String>.from(wordData['examples']) : [],
          );
        }).toList();

        // 导航到分析结果页面
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AnalyzeResultScreen(words: words),
          ),
        );
      } else {
        throw Exception('扫描失败: ${scanResponse['error'] ?? '未知错误'}');
      }
    } catch (e) {
      print('上传失败: $e');
      String errorMessage = '上传失败';
      String details = '';

      if (e.toString().contains('网络')) {
        errorMessage = '网络连接失败';
        details = '请检查网络连接后重试';
      } else if (e.toString().contains('超时')) {
        errorMessage = '请求超时';
        details = '服务器响应超时，请稍后重试';
      } else if (e.toString().contains('权限')) {
        errorMessage = '权限不足';
        details = '请检查应用权限设置';
      } else {
        errorMessage = '上传失败';
        details = '请稍后重试';
      }

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(errorMessage),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(details),
              const SizedBox(height: 8),
              Text(
                '错误详情: ${e.toString()}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _uploadImage();
              },
              child: const Text('重试'),
            ),
          ],
        ),
      );
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }
}
