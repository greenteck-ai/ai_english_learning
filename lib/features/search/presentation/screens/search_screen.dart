/// 搜索页面
/// 
/// 应用的搜索页面，用于搜索单词
import 'package:flutter/material.dart';

/// 搜索页面
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('搜索'),
      ),
      body: Container(
        color: Colors.white,
        child: const Center(
          child: Text('搜索功能开发中...'),
        ),
      ),
    );
  }
}