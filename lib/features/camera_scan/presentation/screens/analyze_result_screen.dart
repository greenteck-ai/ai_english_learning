/// 分析结果页面
/// 
/// 用于显示相机扫描后分析出的高频词汇
import 'package:flutter/material.dart';

// 高频词汇模型
class HighFrequencyWord {
  final String word;
  final int count;
  final double frequency;
  final String level;
  final String definition;
  final List<String> examples;

  HighFrequencyWord({
    required this.word,
    required this.count,
    required this.frequency,
    required this.level,
    required this.definition,
    required this.examples,
  });
}

class AnalyzeResultScreen extends StatefulWidget {
  final List<HighFrequencyWord> words;

  const AnalyzeResultScreen({super.key, required this.words});

  @override
  State<AnalyzeResultScreen> createState() => _AnalyzeResultScreenState();
}

class _AnalyzeResultScreenState extends State<AnalyzeResultScreen> {
  HighFrequencyWord? _selectedWord;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // 模拟数据加载过程
    Future.delayed(const Duration(milliseconds: 800), () {
      setState(() {
        _isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('分析结果'),
        actions: [
          if (!_isLoading)
            IconButton(
              onPressed: _exportResults,
              icon: const Icon(Icons.download),
            ),
        ],
      ),
      body: _isLoading ? _buildLoadingScreen() : _buildResultContent(),
    );
  }

  // 构建加载屏幕
  Widget _buildLoadingScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            child: CircularProgressIndicator(
              strokeWidth: 8,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            '正在加载分析结果...',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  // 构建结果内容
  Widget _buildResultContent() {
    return Column(
      children: [
        // 结果统计
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem('总词汇数', '${widget.words.length}'),
                  _buildStatItem('高频词汇', '${widget.words.length}'),
                  _buildStatItem('平均频率', '${(widget.words.map((w) => w.frequency).reduce((a, b) => a + b) / widget.words.length).toStringAsFixed(2)}'),
                ],
              ),
            ),
          ),
        ),

        // 高频词汇列表
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: widget.words.length,
            itemBuilder: (context, index) {
              final word = widget.words[index];
              return _buildWordItem(word);
            },
          ),
        ),

        // 词汇详情弹窗
        if (_selectedWord != null)
          _buildWordDetailDialog(_selectedWord!)
      ],
    );
  }

  // 构建统计项
  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  // 构建词汇项
  Widget _buildWordItem(HighFrequencyWord word) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedWord = word;
        });
      },
      child: Card(
        elevation: 2,
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    word.word,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: _getLevelColor(word.level),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          word.level,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '出现 ${word.count} 次',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }

  // 根据词汇等级获取颜色
  Color _getLevelColor(String level) {
    switch (level.toLowerCase()) {
      case 'beginner':
        return Colors.green;
      case 'intermediate':
        return Colors.blue;
      case 'advanced':
        return Colors.orange;
      case 'expert':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // 构建词汇详情弹窗
  Widget _buildWordDetailDialog(HighFrequencyWord word) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  word.word,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _selectedWord = null;
                    });
                  },
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 词汇等级
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: _getLevelColor(word.level),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                word.level,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 词汇释义
            const Text(
              '释义',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              word.definition,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),

            // 例句
            const Text(
              '例句',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...word.examples.map((example) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    '• $example',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                )),
            const SizedBox(height: 16),

            // 操作按钮
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                ElevatedButton(
                  onPressed: () {
                    // TODO: 实现添加到词汇库功能
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('已添加到词汇库')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                  ),
                  child: const Text('添加到词汇库'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _selectedWord = null;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey,
                  ),
                  child: const Text('关闭'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 导出结果
  void _exportResults() {
    // TODO: 实现结果导出功能
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('导出功能开发中...')),
    );
  }
}
