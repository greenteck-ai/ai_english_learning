/// 相机扫描屏幕
/// 
/// 
/// 用于拍照扫描试卷或文章
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import 'package:ai_english_learning/features/camera_scan/presentation/screens/image_preview_screen.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;
  bool _isPermissionGranted = false;
  bool _isCameraInitialized = false;
  bool _isTakingPicture = false;

  @override
  void initState() {
    super.initState();
    _checkCameraPermission();
    _showGuideDialog();
  }

  // 显示操作引导对话框
  void _showGuideDialog() {
    // 延迟显示引导对话框，让用户先看到相机预览
    Future.delayed(const Duration(milliseconds: 1000), () {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('使用指南'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('如何使用相机扫描功能：'),
              const SizedBox(height: 8),
              Text(
                '1. 对准需要扫描的英文文章\n2. 确保光线充足，文字清晰\n3. 点击下方蓝色圆形按钮拍照\n4. 在预览页面确认图片后点击"上传分析"\n5. 等待系统分析并查看高频词汇',
                style: const TextStyle(
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '提示：请确保相机稳定，避免拍摄模糊的图片',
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
              child: const Text('不再显示'),
            ),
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
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // 检查相机权限
  Future<void> _checkCameraPermission() async {
    final permissionStatus = await Permission.camera.request();
    
    if (permissionStatus.isGranted) {
      setState(() {
        _isPermissionGranted = true;
      });
      _initializeCamera();
    } else {
      setState(() {
        _isPermissionGranted = false;
      });
      _showPermissionDeniedDialog();
    }
  }

  // 显示权限被拒绝的对话框
  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('相机权限被拒绝'),
        content: const Text('请在设备设置中开启相机权限，以便使用扫描功能。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('去设置'),
          ),
        ],
      ),
    );
  }

  // 初始化相机
  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      final firstCamera = cameras.first;

      _controller = CameraController(
        firstCamera,
        ResolutionPreset.high,
      );

      _initializeControllerFuture = _controller.initialize();
      await _initializeControllerFuture;

      setState(() {
        _isCameraInitialized = true;
      });
    } catch (e) {
      print('相机初始化失败: $e');
      _showErrorDialog('相机初始化失败，请重试');
    }
  }

  // 显示错误对话框
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('操作失败'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message),
            const SizedBox(height: 8),
            Text(
              '请检查以下事项：\n1. 相机是否被其他应用占用\n2. 设备是否有足够的存储空间\n3. 网络连接是否正常',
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
              _initializeCamera();
            },
            child: const Text('重试'),
          ),
        ],
      ),
    );
  }

  // 拍照
  Future<void> _takePicture() async {
    try {
      setState(() {
        _isTakingPicture = true;
      });

      await _initializeControllerFuture;
      
      // 模拟拍照动画
      await Future.delayed(const Duration(milliseconds: 200));
      
      final image = await _controller.takePicture();
      
      // 拍照成功后，等待一小段时间再导航
      await Future.delayed(const Duration(milliseconds: 300));
      
      // 这里可以添加图片处理和上传逻辑
      print('拍照成功: ${image.path}');
      
      // 导航到图片预览页面
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ImagePreviewScreen(imagePath: image.path),
        ),
      );
    } catch (e) {
      print('拍照失败: $e');
      _showErrorDialog('拍照失败，请重试');
    } finally {
      setState(() {
        _isTakingPicture = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('拍照扫描'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (!_isPermissionGranted) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.camera_alt, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('需要相机权限才能使用扫描功能'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _checkCameraPermission,
              child: const Text('重新请求权限'),
            ),
          ],
        ),
      );
    }

    if (!_isCameraInitialized) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('正在初始化相机...'),
          ],
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        // 相机预览
        CameraPreview(_controller),
        
        // 拍照按钮
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            margin: const EdgeInsets.only(bottom: 32),
            child: GestureDetector(
              onTap: _isTakingPicture ? null : _takePicture,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: _isTakingPicture ? 80 : 100,
                height: _isTakingPicture ? 80 : 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isTakingPicture ? Colors.grey : Colors.blue,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    Icons.camera,
                    size: _isTakingPicture ? 24 : 32,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
