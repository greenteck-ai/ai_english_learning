---
name: "data-persistence"
description: "Manages data persistence and vocabulary library for AI English learning app. Invoke when implementing local storage, database operations, or user word collection management."
---

# 数据持久化与单词库管理

## 功能描述

本技能用于实现AI英语学习App的数据持久化和单词库管理功能，支持用户标记和收录单词到个人单词库，统计单词出现次数，并提供完整的本地存储解决方案。所有实现均基于Flutter前端，不依赖后端服务。

## 技术实现

### 本地存储架构

```dart
// 数据库管理器
class WordDatabaseHelper {
  static Database? _database;
  
  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }
  
  static Future<Database> _initDatabase() async {
    final directory = await getApplicationDocumentsDirectory();
    final path = join(directory.path, 'words.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) {
        return db.execute(
          '''
          CREATE TABLE words (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            word TEXT UNIQUE,
            phonetic TEXT,
            definition TEXT,
            frequency INTEGER DEFAULT 0,
            is_collected INTEGER DEFAULT 0,
            is_high_frequency INTEGER DEFAULT 0,
            is_rare INTEGER DEFAULT 0,
            last_reviewed TIMESTAMP,
            review_count INTEGER DEFAULT 0,
            mastery_level INTEGER DEFAULT 0,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
          )
          '''
        );
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'ALTER TABLE words ADD COLUMN last_reviewed TIMESTAMP'
          );
          await db.execute(
            'ALTER TABLE words ADD COLUMN review_count INTEGER DEFAULT 0'
          );
          await db.execute(
            'ALTER TABLE words ADD COLUMN mastery_level INTEGER DEFAULT 0'
          );
        }
      },
    );
  }
  
  // 添加单词
  static Future<void> addWord(Word word) async {
    final db = await database;
    await db.insert(
      'words',
      word.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  
  // 批量添加单词
  static Future<void> addWords(List<Word> words) async {
    final db = await database;
    final batch = db.batch();
    for (final word in words) {
      batch.insert(
        'words',
        word.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit();
  }
  
  // 更新单词
  static Future<void> updateWord(String word, Map<String, dynamic> data) async {
    final db = await database;
    data['updated_at'] = DateTime.now().toIso8601String();
    await db.update(
      'words',
      data,
      where: 'word = ?',
      whereArgs: [word],
    );
  }
  
  // 标记单词为已收藏
  static Future<void> collectWord(String word) async {
    final db = await database;
    await db.update(
      'words',
      {'is_collected': 1, 'updated_at': DateTime.now().toIso8601String()},
      where: 'word = ?',
      whereArgs: [word],
    );
  }
  
  // 取消收藏单词
  static Future<void> uncollectWord(String word) async {
    final db = await database;
    await db.update(
      'words',
      {'is_collected': 0, 'updated_at': DateTime.now().toIso8601String()},
      where: 'word = ?',
      whereArgs: [word],
    );
  }
  
  // 获取所有收藏的单词
  static Future<List<Word>> getCollectedWords() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'words',
      where: 'is_collected = ?',
      whereArgs: [1],
      orderBy: 'created_at DESC',
    );
    return List.generate(maps.length, (i) => Word.fromMap(maps[i]));
  }
  
  // 获取所有单词
  static Future<List<Word>> getAllWords() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'words',
      orderBy: 'frequency DESC',
    );
    return List.generate(maps.length, (i) => Word.fromMap(maps[i]));
  }
  
  // 根据单词获取信息
  static Future<Word?> getWord(String word) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'words',
      where: 'word = ?',
      whereArgs: [word],
    );
    if (maps.isEmpty) return null;
    return Word.fromMap(maps[0]);
  }
  
  // 检查单词是否已收藏
  static Future<bool> isWordCollected(String word) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'words',
      where: 'word = ? AND is_collected = ?',
      whereArgs: [word, 1],
    );
    return maps.isNotEmpty;
  }
  
  // 获取单词出现次数
  static Future<int> getWordFrequency(String word) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'words',
      where: 'word = ?',
      columns: ['frequency'],
      whereArgs: [word],
    );
    if (maps.isEmpty) return 0;
    return maps[0]['frequency'] as int;
  }
  
  // 增加单词出现次数
  static Future<void> incrementWordFrequency(String word) async {
    final db = await database;
    await db.rawUpdate(
      'UPDATE words SET frequency = frequency + 1, updated_at = ? WHERE word = ?',
      [DateTime.now().toIso8601String(), word],
    );
  }
  
  // 获取高频词列表
  static Future<List<Word>> getHighFrequencyWords({int minFrequency = 3}) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'words',
      where: 'is_high_frequency = ? OR frequency >= ?',
      whereArgs: [1, minFrequency],
      orderBy: 'frequency DESC',
    );
    return List.generate(maps.length, (i) => Word.fromMap(maps[i]));
  }
  
  // 获取生僻词列表
  static Future<List<Word>> getRareWords() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'words',
      where: 'is_rare = ?',
      whereArgs: [1],
      orderBy: 'word ASC',
    );
    return List.generate(maps.length, (i) => Word.fromMap(maps[i]));
  }
  
  // 搜索单词
  static Future<List<Word>> searchWords(String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'words',
      where: 'word LIKE ? OR definition LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'frequency DESC',
    );
    return List.generate(maps.length, (i) => Word.fromMap(maps[i]));
  }
  
  // 获取单词统计信息
  static Future<WordStats> getWordStats() async {
    final db = await database;
    final totalResult = await db.rawQuery('SELECT COUNT(*) as count FROM words');
    final collectedResult = await db.rawQuery('SELECT COUNT(*) as count FROM words WHERE is_collected = 1');
    final highFreqResult = await db.rawQuery('SELECT COUNT(*) as count FROM words WHERE is_high_frequency = 1 OR frequency >= 3');
    final rareResult = await db.rawQuery('SELECT COUNT(*) as count FROM words WHERE is_rare = 1');
    
    return WordStats(
      totalWords: totalResult[0]['count'] as int,
      collectedWords: collectedResult[0]['count'] as int,
      highFrequencyWords: highFreqResult[0]['count'] as int,
      rareWords: rareResult[0]['count'] as int,
    );
  }
  
  // 清空所有收藏
  static Future<void> clearCollectedWords() async {
    final db = await database;
    await db.delete(
      'words',
      where: 'is_collected = ?',
      whereArgs: [1],
    );
  }
  
  // 清空所有数据
  static Future<void> clearAllWords() async {
    final db = await database;
    await db.delete('words');
  }
  
  // 删除单个单词
  static Future<void> deleteWord(String word) async {
    final db = await database;
    await db.delete(
      'words',
      where: 'word = ?',
      whereArgs: [word],
    );
  }
  
  // 批量更新单词
  static Future<void> updateWords(List<String> words, Map<String, dynamic> data) async {
    final db = await database;
    final batch = db.batch();
    for (final word in words) {
      data['updated_at'] = DateTime.now().toIso8601String();
      batch.update(
        'words',
        data,
        where: 'word = ?',
        whereArgs: [word],
      );
    }
    await batch.commit();
  }
  
  // 更新学习进度
  static Future<void> updateLearningProgress(String word, bool mastered) async {
    final db = await database;
    final currentWord = await getWord(word);
    if (currentWord != null) {
      await db.rawUpdate(
        '''
        UPDATE words SET 
          review_count = review_count + 1,
          mastery_level = CASE 
            WHEN ? = 1 THEN MIN(mastery_level + 1, 5)
            ELSE MAX(mastery_level - 1, 0)
          END,
          last_reviewed = ?,
          updated_at = ?
        WHERE word = ?
        ''',
        [
          mastered ? 1 : 0,
          DateTime.now().toIso8601String(),
          DateTime.now().toIso8601String(),
          word,
        ],
      );
    }
  }
}
```

### 单词数据模型

```dart
// 单词模型
class Word {
  final int? id;
  final String word;
  final String phonetic;
  final String definition;
  final String? examples;
  final int frequency;
  final bool isCollected;
  final bool isHighFrequency;
  final bool isRare;
  final DateTime? lastReviewed;
  final int reviewCount;
  final int masteryLevel;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  Word({
    this.id,
    required this.word,
    required this.phonetic,
    required this.definition,
    this.examples,
    this.frequency = 0,
    this.isCollected = false,
    this.isHighFrequency = false,
    this.isRare = false,
    this.lastReviewed,
    this.reviewCount = 0,
    this.masteryLevel = 0,
    this.createdAt,
    this.updatedAt,
  });
  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'word': word,
      'phonetic': phonetic,
      'definition': definition,
      'examples': examples,
      'frequency': frequency,
      'is_collected': isCollected ? 1 : 0,
      'is_high_frequency': isHighFrequency ? 1 : 0,
      'is_rare': isRare ? 1 : 0,
      'last_reviewed': lastReviewed?.toIso8601String(),
      'review_count': reviewCount,
      'mastery_level': masteryLevel,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
  
  static Word fromMap(Map<String, dynamic> map) {
    return Word(
      id: map['id'] as int?,
      word: map['word'] as String,
      phonetic: map['phonetic'] as String,
      definition: map['definition'] as String,
      examples: map['examples'] as String?,
      frequency: map['frequency'] as int? ?? 0,
      isCollected: (map['is_collected'] as int? ?? 0) == 1,
      isHighFrequency: (map['is_high_frequency'] as int? ?? 0) == 1,
      isRare: (map['is_rare'] as int? ?? 0) == 1,
      lastReviewed: map['last_reviewed'] != null 
        ? DateTime.parse(map['last_reviewed'] as String) 
        : null,
      reviewCount: map['review_count'] as int? ?? 0,
      masteryLevel: map['mastery_level'] as int? ?? 0,
      createdAt: map['created_at'] != null 
        ? DateTime.parse(map['created_at'] as String) 
        : null,
      updatedAt: map['updated_at'] != null 
        ? DateTime.parse(map['updated_at'] as String) 
        : null,
    );
  }
  
  Word copyWith({
    int? id,
    String? word,
    String? phonetic,
    String? definition,
    String? examples,
    int? frequency,
    bool? isCollected,
    bool? isHighFrequency,
    bool? isRare,
    DateTime? lastReviewed,
    int? reviewCount,
    int? masteryLevel,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Word(
      id: id ?? this.id,
      word: word ?? this.word,
      phonetic: phonetic ?? this.phonetic,
      definition: definition ?? this.definition,
      examples: examples ?? this.examples,
      frequency: frequency ?? this.frequency,
      isCollected: isCollected ?? this.isCollected,
      isHighFrequency: isHighFrequency ?? this.isHighFrequency,
      isRare: isRare ?? this.isRare,
      lastReviewed: lastReviewed ?? this.lastReviewed,
      reviewCount: reviewCount ?? this.reviewCount,
      masteryLevel: masteryLevel ?? this.masteryLevel,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

// 单词统计模型
class WordStats {
  final int totalWords;
  final int collectedWords;
  final int highFrequencyWords;
  final int rareWords;
  
  WordStats({
    required this.totalWords,
    required this.collectedWords,
    required this.highFrequencyWords,
    required this.rareWords,
  });
  
  double get collectionRate => totalWords > 0 
    ? collectedWords / totalWords 
    : 0.0;
}
```

### 偏好设置存储

```dart
// 偏好设置管理
class PreferencesHelper {
  static const String _keyDarkMode = 'dark_mode';
  static const String _keyAutoSync = 'auto_sync';
  static const String _keyShowPhonetic = 'show_phonetic';
  static const String _keyFontSize = 'font_size';
  static const String _keyLastSyncTime = 'last_sync_time';
  static const String _keyUserId = 'user_id';
  
  static Future<SharedPreferences> get _prefs async {
    return await SharedPreferences.getInstance();
  }
  
  // 深色模式
  static Future<bool> getDarkMode() async {
    final prefs = await _prefs;
    return prefs.getBool(_keyDarkMode) ?? false;
  }
  
  static Future<void> setDarkMode(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_keyDarkMode, value);
  }
  
  // 自动同步
  static Future<bool> getAutoSync() async {
    final prefs = await _prefs;
    return prefs.getBool(_keyAutoSync) ?? true;
  }
  
  static Future<void> setAutoSync(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_keyAutoSync, value);
  }
  
  // 显示音标
  static Future<bool> getShowPhonetic() async {
    final prefs = await _prefs;
    return prefs.getBool(_keyShowPhonetic) ?? true;
  }
  
  static Future<void> setShowPhonetic(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_keyShowPhonetic, value);
  }
  
  // 字体大小
  static Future<double> getFontSize() async {
    final prefs = await _prefs;
    return prefs.getDouble(_keyFontSize) ?? 16.0;
  }
  
  static Future<void> setFontSize(double value) async {
    final prefs = await _prefs;
    await prefs.setDouble(_keyFontSize, value);
  }
  
  // 最后同步时间
  static Future<DateTime?> getLastSyncTime() async {
    final prefs = await _prefs;
    final timeString = prefs.getString(_keyLastSyncTime);
    return timeString != null ? DateTime.parse(timeString) : null;
  }
  
  static Future<void> setLastSyncTime(DateTime time) async {
    final prefs = await _prefs;
    await prefs.setString(_keyLastSyncTime, time.toIso8601String());
  }
  
  // 用户ID
  static Future<String?> getUserId() async {
    final prefs = await _prefs;
    return prefs.getString(_keyUserId);
  }
  
  static Future<void> setUserId(String userId) async {
    final prefs = await _prefs;
    await prefs.setString(_keyUserId, userId);
  }
  
  // 清除所有设置
  static Future<void> clearAll() async {
    final prefs = await _prefs;
    await prefs.clear();
  }
}
```

### 文件存储服务

```dart
// 文件存储服务
class FileStorageService {
  static const String _scannedImagesDir = 'scanned_images';
  static const String _exportsDir = 'exports';
  static const String _backupsDir = 'backups';
  
  static Future<Directory> get _imagesDirectory async {
    final directory = await getApplicationDocumentsDirectory();
    final dir = Directory('${directory.path}/$_scannedImagesDir');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }
  
  static Future<Directory> get _exportsDirectory async {
    final directory = await getApplicationDocumentsDirectory();
    final dir = Directory('${directory.path}/$_exportsDir');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }
  
  static Future<Directory> get _backupsDirectory async {
    final directory = await getApplicationDocumentsDirectory();
    final dir = Directory('${directory.path}/$_backupsDir');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }
  
  // 保存扫描的图片
  static Future<String> saveScannedImage(File image, String fileName) async {
    final directory = await _imagesDirectory;
    final file = File('${directory.path}/$fileName');
    await image.copy(file.path);
    return file.path;
  }
  
  // 获取扫描图片列表
  static Future<List<String>> getScannedImages() async {
    final directory = await _imagesDirectory;
    final files = directory.listSync();
    return files
        .whereType<File>()
        .map((file) => file.path)
        .toList();
  }
  
  // 删除扫描图片
  static Future<void> deleteScannedImage(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }
  
  // 导出单词库为CSV
  static Future<String> exportToCsv(List<Word> words) async {
    final directory = await _exportsDirectory;
    final fileName = 'wordlist_${DateTime.now().millisecondsSinceEpoch}.csv';
    final file = File('${directory.path}/$fileName');
    
    final buffer = StringBuffer();
    buffer.writeln('word,phonetic,definition,frequency,is_collected,is_high_frequency,is_rare,created_at');
    
    for (final word in words) {
      buffer.writeln(
        '${word.word},${word.phonetic},"${word.definition.replaceAll('"', '""')}",${word.frequency},${word.isCollected ? 1 : 0},${word.isHighFrequency ? 1 : 0},${word.isRare ? 1 : 0},${word.createdAt?.toIso8601String() ?? ''}'
      );
    }
    
    await file.writeAsString(buffer.toString());
    return file.path;
  }
  
  // 导出单词库为JSON
  static Future<String> exportToJson(List<Word> words) async {
    final directory = await _exportsDirectory;
    final fileName = 'wordlist_${DateTime.now().millisecondsSinceEpoch}.json';
    final file = File('${directory.path}/$fileName');
    
    final jsonData = {
      'export_time': DateTime.now().toIso8601String(),
      'total_words': words.length,
      'words': words.map((word) => word.toMap()).toList(),
    };
    
    await file.writeAsString(jsonEncode(jsonData));
    return file.path;
  }
  
  // 从JSON导入单词库
  static Future<List<Word>> importFromJson(String filePath) async {
    final file = File(filePath);
    final jsonData = jsonDecode(await file.readAsString());
    
    final words = (jsonData['words'] as List)
        .map((item) => Word.fromMap(item))
        .toList();
    
    await WordDatabaseHelper.addWords(words);
    return words;
  }
  
  // 创建备份
  static Future<String> createBackup() async {
    final directory = await _backupsDirectory;
    final fileName = 'backup_${DateTime.now().millisecondsSinceEpoch}.json';
    final file = File('${directory.path}/$fileName');
    
    final allWords = await WordDatabaseHelper.getAllWords();
    final jsonData = {
      'backup_time': DateTime.now().toIso8601String(),
      'version': 1,
      'words': allWords.map((word) => word.toMap()).toList(),
    };
    
    await file.writeAsString(jsonEncode(jsonData));
    return file.path;
  }
  
  // 从备份恢复
  static Future<void> restoreFromBackup(String filePath) async {
    final words = await importFromJson(filePath);
    print('已从备份恢复 ${words.length} 个单词');
  }
}
```

## 功能模块

### 1. 本地数据库模块
- SQLite数据库操作
- 数据模型设计
- CRUD操作实现
- 数据库版本管理

### 2. 单词库管理模块
- 单词添加与移除
- 单词标记与收藏
- 单词分类与标签
- 批量操作支持

### 3. 统计分析模块
- 单词出现次数统计
- 学习进度追踪
- 词汇量增长分析
- 掌握程度评估

### 4. 数据导入导出模块
- 单词库导出为CSV格式
- 单词库导出为JSON格式
- 从JSON文件导入
- 备份与恢复功能

### 5. 文件存储模块
- 扫描图片存储
- 图片管理与清理
- 导出文件管理

## 最佳实践

### 1. 性能优化
- 使用索引加速数据库查询
- 实现批量操作减少数据库交互
- 使用缓存减少重复查询
- 定期清理过期数据

### 2. 数据一致性
- 实现事务管理确保数据一致性
- 设计合理的数据校验机制
- 定期数据备份防止数据丢失

### 3. 用户体验
- 提供离线使用功能
- 实时反馈操作结果
- 支持批量操作提高效率
- 实现搜索和筛选功能

### 4. 安全性
- 加密存储敏感数据
- 实现数据访问控制
- 防止SQL注入攻击

## 集成指南

### 1. 依赖配置

```yaml
dependencies:
  sqflite: ^2.0.0+4
  path_provider: ^2.0.0
  shared_preferences: ^2.0.0
  dartz: ^0.10.0
```

### 2. 数据库初始化

```dart
// 在main.dart中初始化
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 初始化数据库
  await WordDatabaseHelper.database;
  
  // 加载设置
  final darkMode = await PreferencesHelper.getDarkMode();
  
  runApp(MyApp(isDarkMode: darkMode));
}
```

### 3. 测试建议

- 测试数据库CRUD操作的正确性
- 测试大量数据下的性能表现
- 测试离线模式下的功能可用性
- 测试导入导出功能的正确性

## 数据同步策略

### 1. 本地数据管理
- 所有数据优先存储在本地
- 实现完整的数据管理功能
- 支持数据的导入导出

### 2. 备份策略
- 定期自动创建备份
- 支持手动创建备份
- 备份文件管理

### 3. 数据迁移
- 支持数据库版本升级
- 平滑的数据迁移机制
- 保留历史数据

## 数据导出格式

### 1. CSV格式

```csv
word,phonetic,definition,frequency,is_collected,is_high_frequency,is_rare,created_at
apple,/ˈæpl/,A fruit,10,1,1,0,2023-01-01T00:00:00Z
banana,/bəˈnɑːnə/,A yellow fruit,5,0,0,0,2023-01-02T00:00:00Z
```

### 2. JSON格式

```json
{
  "export_time": "2023-01-01T00:00:00Z",
  "total_words": 2,
  "words": [
    {
      "word": "apple",
      "phonetic": "/ˈæpl/",
      "definition": "A fruit",
      "frequency": 10,
      "is_collected": true,
      "is_high_frequency": true,
      "is_rare": false,
      "created_at": "2023-01-01T00:00:00Z"
    }
  ]
}
```

## 核心功能实现

### 1. 单词收藏功能

```dart
// 收藏单词
void collectWord(Word word) async {
  await WordDatabaseHelper.collectWord(word.word);
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('已添加到单词库')),
  );
}

// 取消收藏单词
void uncollectWord(Word word) async {
  await WordDatabaseHelper.uncollectWord(word.word);
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('已从单词库移除')),
  );
}
```

### 2. 单词统计功能

```dart
// 显示单词统计信息
Widget buildWordStats() {
  return FutureBuilder<WordStats>(
    future: WordDatabaseHelper.getWordStats(),
    builder: (context, snapshot) {
      if (snapshot.hasData) {
        final stats = snapshot.data!;
        return Column(
          children: [
            Text('总单词数: ${stats.totalWords}'),
            Text('已收藏: ${stats.collectedWords}'),
            Text('高频词: ${stats.highFrequencyWords}'),
            Text('生僻词: ${stats.rareWords}'),
          ],
        );
      }
      return CircularProgressIndicator();
    },
  );
}
```

### 3. 单词库管理界面

```dart
// 单词库列表
Widget buildWordList() {
  return FutureBuilder<List<Word>>(
    future: WordDatabaseHelper.getCollectedWords(),
    builder: (context, snapshot) {
      if (snapshot.hasData) {
        return ListView.builder(
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final word = snapshot.data![index];
            return ListTile(
              title: Text(word.word),
              subtitle: Text(word.phonetic),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('出现: ${word.frequency}次'),
                  if (word.isHighFrequency)
                    Icon(Icons.star, size: 16, color: Colors.amber),
                ],
              ),
              onTap: () => showWordDetails(word),
            );
          },
        );
      }
      return CircularProgressIndicator();
    },
  );
}
```

### 4. 搜索功能

```dart
// 搜索单词
Widget buildSearchBar() {
  return TextField(
    decoration: InputDecoration(
      hintText: '搜索单词',
      prefixIcon: Icon(Icons.search),
    ),
    onChanged: (query) async {
      final results = await WordDatabaseHelper.searchWords(query);
      setState(() {
        searchResults = results;
      });
    },
  );
}
```

### 5. 导出功能

```dart
// 导出单词库
Future<void> exportWordList() async {
  final words = await WordDatabaseHelper.getAllWords();
  
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('选择导出格式'),
      children: [
        TextButton(
          onPressed: () async {
            Navigator.pop(context);
            final path = await FileStorageService.exportToCsv(words);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('已导出到: $path')),
            );
          },
          child: Text('CSV格式'),
        ),
        TextButton(
          onPressed: () async {
            Navigator.pop(context);
            final path = await FileStorageService.exportToJson(words);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('已导出到: $path')),
            );
          },
          child: Text('JSON格式'),
        ),
      ],
    ),
  );
}
```
