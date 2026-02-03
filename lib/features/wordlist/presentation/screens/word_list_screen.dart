/// 单词库屏幕
/// 
/// 管理用户收藏的单词
import 'package:flutter/material.dart';

class WordListScreen extends StatelessWidget {
  const WordListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('单词库'),
      ),
      body: const Center(
        child: Text('单词库功能开发中...'),
      ),
    );
  }
}
