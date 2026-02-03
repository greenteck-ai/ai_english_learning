/// 词汇分析屏幕
/// 
/// 显示词汇分析结果，包括高频词和生僻词
import 'package:flutter/material.dart';

class AnalyzeScreen extends StatelessWidget {
  const AnalyzeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('词汇分析'),
      ),
      body: const Center(
        child: Text('词汇分析功能开发中...'),
      ),
    );
  }
}
