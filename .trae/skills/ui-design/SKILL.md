---
name: "ui-design"
description: "Flutter页面设计代码规范，确保代码简洁高效、易维护、带清晰注释。"
---

# Flutter页面设计代码规范

## 重要说明

**本Skill仅提供Flutter代码规范、命名约定、性能优化等通用指导，不包含具体的页面布局实现。**

在实际开发中：
1. 应严格按照用户提供的设计文件（如Figma、Sketch等）进行页面布局实现
2. 保持代码结构清晰、模块化，便于维护
3. 遵循本规范中的代码风格和最佳实践
4. 确保代码注释清晰，功能模块划分合理

## 1. 组织结构

### 1.1 目录结构

```
lib/
├── app/              # 应用核心配置
│   ├── routes.dart   # 路由配置
│   ├── theme.dart    # 主题配置
│   └── app.dart      # 应用入口
├── features/         # 功能模块
│   ├── camera_scan/  # 相机扫描模块
│   │   ├── presentation/  # 展示层
│   │   │   ├── screens/   # 页面
│   │   │   ├── widgets/   # 组件
│   │   │   └── controllers/ # 控制器
│   │   ├── domain/        # 领域层
│   │   └── data/          # 数据层
│   ├── vocabulary/   # 词汇分析模块
│   ├── wordlist/     # 单词库模块
│   └── settings/     # 设置模块
├── common/           # 通用组件和工具
│   ├── widgets/      # 通用组件
│   ├── utils/        # 工具类
│   └── constants/    # 常量
└── main.dart         # 应用主入口
```

### 1.2 文件命名

| 文件类型       | 命名规则                | 示例                         |
|-------------|---------------------|----------------------------|
| 页面文件       | `*_screen.dart`     | `home_screen.dart`         |
| 组件文件       | `*_widget.dart`     | `feature_card_widget.dart` |
| 控制器文件      | `*_controller.dart` | `camera_controller.dart`   |
| 服务文件       | `*_service.dart`    | `ocr_service.dart`         |
| 模型文件       | `*_model.dart`      | `word_model.dart`          |
| 工具文件       | `*_utils.dart`      | `image_utils.dart`         |
| 常量文件       | `*_constants.dart`  | `app_constants.dart`       |
| 路由文件       | `routes.dart`       | `routes.dart`              |
| 主题文件       | `theme.dart`        | `theme.dart`               |

## 2. 命名规范

### 2.1 类命名
- 使用大驼峰命名法 (PascalCase)
- 类名应清晰表达其用途
- 避免使用缩写，除非是广泛认可的缩写

```dart
// 正确示例
class HomeScreen extends StatelessWidget { ... }
class FeatureCard extends StatelessWidget { ... }
class WordDatabaseHelper { ... }

// 错误示例
class home_screen extends StatelessWidget { ... }
class FC extends StatelessWidget { ... }
```

### 2.2 变量命名
- 使用小驼峰命名法 (camelCase)
- 变量名应清晰表达其含义
- 避免使用单字母变量，除非在循环中

```dart
// 正确示例
final String appTitle = 'AI英语学习';
final List<Word> wordList = [];
final bool isDarkMode = false;

// 错误示例
final String app_title = 'AI英语学习';
final List<Word> wl = [];
final bool dm = false;
```

### 2.3 方法命名
- 使用小驼峰命名法 (camelCase)
- 方法名应使用动词开头，清晰表达其功能
- 避免使用缩写

```dart
// 正确示例
void initializeCamera() { ... }
Future<void> takePicture() async { ... }
void toggleDarkMode() { ... }

// 错误示例
void initCam() { ... }
Future<void> pic() async { ... }
void tdm() { ... }
```

### 2.4 常量命名
- 使用全大写字母，单词间用下划线分隔 (SNAKE_CASE)
- 常量应放在单独的常量文件中
- 避免在代码中直接使用魔法数字

```dart
// 正确示例
const int MAX_WORDS = 100;
const double CARD_BORDER_RADIUS = 12.0;
const Duration ANIMATION_DURATION = Duration(milliseconds: 300);

// 错误示例
const int maxWords = 100;
const double cardBorderRadius = 12.0;
const Duration animationDuration = Duration(milliseconds: 300);
```

### 2.5 枚举命名
- 使用大驼峰命名法 (PascalCase)
- 枚举值使用大驼峰命名法

```dart
// 正确示例
enum WordType {
  highFrequency,
  rare,
  normal,
}

// 错误示例
enum word_type {
  high_frequency,
  rare,
  normal,
}
```

## 3. 代码风格

### 3.1 缩进和空格
- 使用4个空格进行缩进
- 在操作符前后添加空格
- 在逗号后添加空格
- 保持代码行长度不超过80个字符

```dart
// 正确示例
final Word word = Word(
  word: 'example',
  phonetic: '/ɪɡˈzɑːmpl/',
  definition: 'An instance serving as a model',
);

if (isDarkMode) {
  return ThemeData.dark();
} else {
  return ThemeData.light();
}

// 错误示例
final Word word=Word(
  word:'example',
  phonetic:'/ɪɡˈzɑːmpl/',
  definition:'An instance serving as a model',
);

if(isDarkMode){
  return ThemeData.dark();
}else{
  return ThemeData.light();
}
```

### 3.2 空行使用
- 在类的方法之间添加空行
- 在逻辑块之间添加空行
- 避免连续的空行

```dart
// 正确示例
class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildBody(),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildAppBar() {
    return AppBar(
      title: const Text('AI英语学习'),
    );
  }

  Widget _buildBody() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 内容
          ],
        ),
      ),
    );
  }
}

// 错误示例
class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('AI英语学习'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // 内容
            ],
          ),
        ),
      ),
    );
  }
}
```

### 3.3 注释规范

#### 3.3.1 类注释
- 使用 `///` 进行文档注释
- 描述类的用途和功能
- 包含参数说明（如果有）

```dart
/// 首页屏幕
/// 
/// 应用的主页面，展示核心功能入口
class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // 实现
  }
}
```

#### 3.3.2 方法注释
- 使用 `///` 进行文档注释
- 描述方法的功能
- 包含参数说明
- 包含返回值说明

```dart
/// 初始化相机
/// 
/// 请求相机权限并初始化相机控制器
/// 
/// Returns: Future<void> - 初始化完成的Future
Future<void> initializeCamera() async {
  // 实现
}
```

#### 3.3.3 代码注释
- 使用 `//` 进行单行注释
- 注释应简洁明了
- 只注释复杂或难以理解的代码
- 避免注释显而易见的代码

```dart
// 正确示例
// 检查相机权限
final status = await Permission.camera.request();
if (status != PermissionStatus.granted) {
  throw Exception('相机权限被拒绝');
}

// 错误示例
// 声明变量
final status = await Permission.camera.request();
// 检查权限
if (status != PermissionStatus.granted) {
  // 抛出异常
  throw Exception('相机权限被拒绝');
}
```

### 3.4 代码组织

#### 3.4.1 导入顺序
1. Dart标准库
2. Flutter核心库
3. 第三方库
4. 本地库

```dart
// 正确示例
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:camera/camera.dart';
import 'package:provider/provider.dart';

import '../common/utils/image_utils.dart';
import '../data/models/word_model.dart';

// 错误示例
import 'package:provider/provider.dart';
import '../common/utils/image_utils.dart';
import 'dart:async';
import 'package:flutter/material.dart';
```

#### 3.4.2 Widget构建顺序
- 先构建主要布局
- 再构建子组件
- 最后构建交互逻辑

```dart
// 正确示例
@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: _buildAppBar(),
    body: _buildBody(),
    bottomNavigationBar: _buildBottomNavigationBar(),
  );
}

Widget _buildAppBar() {
  return AppBar(
    title: const Text('AI英语学习'),
  );
}

Widget _buildBody() {
  return SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // 内容
        ],
      ),
    ),
  );
}

// 错误示例
@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: Text('AI英语学习'),
      actions: [
        IconButton(
          icon: Icon(Icons.settings),
          onPressed: () {
            Navigator.pushNamed(context, '/settings');
          },
        ),
      ],
    ),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '欢迎使用AI英语学习',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 24),
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              children: [
                // 卡片内容
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
```

## 4. 性能优化

### 4.1 Widget优化

#### 4.1.1 使用const构造器
- 对于不变的Widget，使用const构造器
- 减少Widget重建

```dart
// 正确示例
const Text('AI英语学习', style: TextStyle(fontSize: 20));
const SizedBox(height: 16);

// 错误示例
Text('AI英语学习', style: TextStyle(fontSize: 20));
SizedBox(height: 16);
```

#### 4.1.2 使用Key
- 对于列表项，使用唯一的Key
- 提高列表滚动性能

```dart
// 正确示例
ListView.builder(
  itemCount: words.length,
  itemBuilder: (context, index) {
    final word = words[index];
    return ListTile(
      key: Key(word.word),
      title: Text(word.word),
    );
  },
);

// 错误示例
ListView.builder(
  itemCount: words.length,
  itemBuilder: (context, index) {
    final word = words[index];
    return ListTile(
      title: Text(word.word),
    );
  },
);
```

#### 4.1.3 避免在build方法中执行耗时操作
- 不要在build方法中执行网络请求、数据库操作等耗时操作
- 使用FutureBuilder或StreamBuilder处理异步操作

```dart
// 正确示例
class WordListScreen extends StatefulWidget {
  @override
  _WordListScreenState createState() => _WordListScreenState();
}

class _WordListScreenState extends State<WordListScreen> {
  late Future<List<Word>> _wordsFuture;
  
  @override
  void initState() {
    super.initState();
    _wordsFuture = WordDatabaseHelper.getCollectedWords();
  }
  
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Word>>(
      future: _wordsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('加载失败'));
        } else {
          final words = snapshot.data!;
          return ListView.builder(
            itemCount: words.length,
            itemBuilder: (context, index) {
              final word = words[index];
              return ListTile(title: Text(word.word));
            },
          );
        }
      },
    );
  }
}

// 错误示例
class WordListScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // 错误：在build方法中执行数据库操作
    final words = await WordDatabaseHelper.getCollectedWords();
    
    return ListView.builder(
      itemCount: words.length,
      itemBuilder: (context, index) {
        final word = words[index];
        return ListTile(title: Text(word.word));
      },
    );
  }
}
```

### 4.2 状态管理优化

#### 4.2.1 选择合适的状态管理方案
- 简单状态：使用setState
- 中等复杂度：使用Provider
- 复杂状态：使用Bloc或Riverpod

#### 4.2.2 状态拆分
- 将状态拆分为多个小的状态管理单元
- 避免单一状态管理所有数据

#### 4.2.3 使用Consumer
- 只在需要的地方使用Consumer
- 避免整个Widget树重建

```dart
// 正确示例
Consumer<AppState>(
  builder: (context, appState, child) {
    return Text(
      '词汇量: ${appState.wordList.length}',
      style: Theme.of(context).textTheme.bodyText2,
    );
  },
);

// 错误示例
Consumer<AppState>(
  builder: (context, appState, child) {
    return Scaffold(
      appBar: AppBar(title: Text('AI英语学习')),
      body: Column(
        children: [
          Text('词汇量: ${appState.wordList.length}'),
          // 其他不依赖状态的组件
        ],
      ),
    );
  },
);
```

### 4.3 内存优化

#### 4.3.1 释放资源
- 在dispose方法中释放资源
- 取消Stream订阅
- 释放Controller

```dart
// 正确示例
class CameraScreen extends StatefulWidget {
  @override
  _CameraScreenState createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  late CameraController _controller;
  late StreamSubscription _subscription;
  
  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _subscription = someStream.listen((data) {
      // 处理数据
    });
  }
  
  @override
  void dispose() {
    _controller.dispose();
    _subscription.cancel();
    super.dispose();
  }
  
  // 其他方法
}

// 错误示例
class CameraScreen extends StatefulWidget {
  @override
  _CameraScreenState createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  late CameraController _controller;
  
  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }
  
  // 错误：没有在dispose中释放资源
  
  // 其他方法
}
```

#### 4.3.2 避免内存泄漏
- 避免使用GlobalKey
- 避免循环引用
- 使用WeakReference处理长生命周期对象

## 5. 错误处理

### 5.1 异常处理

#### 5.1.1 使用try-catch
- 对可能抛出异常的代码使用try-catch
- 捕获具体的异常类型
- 提供有意义的错误信息

```dart
// 正确示例
try {
  final image = await _controller.takePicture();
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => AnalyzeScreen(imagePath: image.path),
    ),
  );
} catch (e) {
  print('Error taking picture: $e');
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('拍照失败，请重试')),
  );
}

// 错误示例
final image = await _controller.takePicture();
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => AnalyzeScreen(imagePath: image.path),
  ),
);
```

#### 5.1.2 错误边界
- 使用ErrorWidget处理Widget构建错误
- 使用FutureBuilder处理异步错误

```dart
// 正确示例
FutureBuilder<List<Word>>(
  future: _wordsFuture,
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return Center(child: CircularProgressIndicator());
    } else if (snapshot.hasError) {
      return Center(child: Text('加载失败，请重试'));
    } else {
      final words = snapshot.data!;
      return ListView.builder(
        itemCount: words.length,
        itemBuilder: (context, index) {
          final word = words[index];
          return ListTile(title: Text(word.word));
        },
      );
    }
  },
);

// 错误示例
FutureBuilder<List<Word>>(
  future: _wordsFuture,
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return Center(child: CircularProgressIndicator());
    } else {
      final words = snapshot.data!;
      return ListView.builder(
        itemCount: words.length,
        itemBuilder: (context, index) {
          final word = words[index];
          return ListTile(title: Text(word.word));
        },
      );
    }
  },
);
```

### 5.2 用户反馈

#### 5.2.1 加载指示器
- 对于耗时操作，显示加载指示器
- 使用CircularProgressIndicator或LinearProgressIndicator

#### 5.2.2 错误提示
- 使用SnackBar显示短期错误提示
- 使用AlertDialog显示重要错误提示
- 使用Toast显示轻量级提示

#### 5.2.3 成功提示
- 使用SnackBar显示操作成功提示
- 使用动画效果增强用户体验

## 6. 测试建议

### 6.1 单元测试
- 测试工具类和辅助方法
- 测试模型类
- 测试服务类

### 6.2 部件测试
- 测试自定义组件
- 测试页面布局
- 测试用户交互

### 6.3 集成测试
- 测试完整的用户流程
- 测试页面导航
- 测试功能集成

### 6.4 测试最佳实践
- 编写清晰的测试用例
- 使用mock模拟依赖
- 测试边界情况
- 测试错误处理

## 7. 代码审查

### 7.1 审查要点
- 代码规范遵循情况
- 性能优化情况
- 错误处理情况
- 代码可读性
- 代码可维护性

### 7.2 审查工具
- 使用flutter analyze进行静态分析
- 使用dartfmt进行代码格式化
- 使用SonarQube进行代码质量分析

## 8. 最佳实践总结

### 8.1 代码风格
- 遵循Dart和Flutter代码规范
- 保持代码风格一致
- 注重代码可读性

### 8.2 性能优化
- 优化Widget重建
- 合理使用状态管理
- 释放不必要的资源

### 8.3 错误处理
- 全面的异常处理
- 友好的用户反馈
- 健壮的错误恢复机制

### 8.4 测试
- 完善的测试覆盖
- 清晰的测试用例
- 持续的测试执行

### 8.5 文档
- 清晰的代码注释
- 完整的API文档
- 详细的开发文档

### 8.6 高级感UI设计原则

#### 8.6.1 超级干净的布局（Minimal Grid）
- 没有阴影、没有花哨渐变、没有粗重边框
- 视觉层级清晰
- 充足的留白（20-32px）
- 轻微圆角（统一16-24）
- 避免硬边界
- 核心原则：越少越贵

#### 8.6.2 统一的光影方向（Subtle Lighting）
- 统一的光影方向（右上→左下）
- 背景渐变+软光层Blur 6-12px
- 透明度控制在8-12%
- 玻璃悬浮感，不花哨

#### 8.6.3 图标设计
- 使用新潮、时尚的图标，具有欧美风格
- 优先选择圆润、柔和的图标样式
- 避免使用尖锐、过时的图标
- 保持图标风格统一（圆形系）
- 线条宽度统一（2px）
- 考虑使用Material 3图标或其他现代图标库

#### 8.6.4 微交互是灵魂（Subtle Motion Cues）
- 点赞轻微缩放：1.0→1.12→1.0
- 刷新icon有120°小旋转
- 底部按钮被点击后有0.5度暗影扩散
- 动画时长：100-180ms
- 避免大而重的动效

#### 8.6.5 用真实内容做视觉测试（Content-first Design）
- 使用真实用户内容做样例
- 简短但真实的动态文案
- 20-500数量级的互动数字
- 真实内容能校验排版是否"会塌陷"

## 9. 示例代码

### 9.1 页面示例

**注意：以下示例仅作为代码结构参考，实际实现应严格按照用户提供的设计文件进行。**

```dart
/// 首页屏幕
/// 
/// 应用的主页面，展示核心功能入口
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 根据设计文件实现布局
      // 示例：appBar: _buildAppBar(),
      // 示例：body: _buildBody(),
      // 示例：bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  // 根据设计文件实现各个部分
  // 示例：PreferredSizeWidget _buildAppBar(BuildContext context) { ... }
  // 示例：Widget _buildBody(BuildContext context) { ... }
  // 示例：Widget _buildBottomNavigationBar(BuildContext context) { ... }
}
```

### 9.2 组件示例

```dart
/// 单词标签组件
/// 
/// 展示单词及其出现次数的标签组件
class WordChip extends StatelessWidget {
  final String word;
  final int count;
  final VoidCallback onTap;
  final bool isRare;

  const WordChip({
    Key? key,
    required this.word,
    required this.count,
    required this.onTap,
    this.isRare = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Chip(
        label: Row(
          children: [
            Text(word),
            const SizedBox(width: 4),
            Text(
              '($count)',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        backgroundColor: isRare
            ? Colors.orange.withOpacity(0.1)
            : Theme.of(context).primaryColor.withOpacity(0.1),
        labelStyle: TextStyle(
          color: isRare ? Colors.orange : Theme.of(context).primaryColor,
        ),
      ),
    );
  }
}
```

### 9.3 服务示例

```dart
/// OCR服务
/// 
/// 提供图像文字识别功能
class OcrService {
  /// 执行OCR识别
  /// 
  /// [image] - 要识别的图像文件
  /// 
  /// Returns: Future<String> - 识别出的文本
  static Future<String> performOCR(File image) async {
    try {
      // 实现OCR识别逻辑
      // 使用Tesseract或Google ML Kit
      return '识别出的文本';
    } catch (e) {
      print('Error performing OCR: $e');
      throw Exception('OCR识别失败');
    }
  }

  /// 处理图像
  /// 
  /// [image] - 原始图像文件
  /// 
  /// Returns: File - 处理后的图像文件
  static Future<File> processImage(File image) async {
    try {
      // 实现图像预处理逻辑
      // 调整大小、增强对比度等
      return image;
    } catch (e) {
      print('Error processing image: $e');
      throw Exception('图像处理失败');
    }
  }
}
```

## 10. 总结

本代码规范旨在确保Flutter项目的代码质量，提高代码的可读性、可维护性和性能。通过遵循这些规范，开发团队可以:

1. 编写更加一致、清晰的代码
2. 减少常见的性能问题
3. 提高应用的稳定性和可靠性
4. 加快开发速度和代码审查效率
5. 降低维护成本和技术债务

希望本规范能够帮助开发团队构建高质量的Flutter应用，为用户提供更好的体验。