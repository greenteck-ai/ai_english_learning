/// 相机扫描屏幕
/// 
/// 
/// 用于拍照扫描试卷或文章
import 'package:flutter/material.dart';

class CameraScreen extends StatelessWidget {
  const CameraScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('拍照扫描'),
      ),
      body: const Center(
        child: Text('相机扫描功能开发中...'),
      ),
    );
  }
}
