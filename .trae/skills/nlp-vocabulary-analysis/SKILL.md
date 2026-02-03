---
name: "nlp-vocabulary-analysis"
description: "Performs NLP-based vocabulary analysis for English texts, identifying high-frequency and rare words with occurrence counts. Invoke when analyzing scanned text or processing vocabulary data."
---

# 自然语言处理与词汇分析

## 功能描述

本技能用于实现AI英语学习App的自然语言处理和词汇分析功能，支持识别文本中的高频词、生僻词，统计单词出现次数，并提供单词的音标和解释。所有实现均基于Flutter前端，不依赖后端服务。

## 技术实现

### 文本分析引擎

```dart
// 文本分析服务
class VocabularyAnalyzer {
  // 停用词列表
  static const Set<String> _stopWords = {
    'the', 'a', 'an', 'and', 'or', 'but', 'in', 'on', 'at', 'to', 'for',
    'with', 'by', 'of', 'is', 'are', 'was', 'were', 'be', 'been', 'being',
    'have', 'has', 'had', 'do', 'does', 'did', 'will', 'would', 'could',
    'should', 'may', 'might', 'must', 'shall', 'can', 'need', 'dare',
    'ought', 'used', 'it', 'its', 'this', 'that', 'these', 'those',
    'i', 'you', 'he', 'she', 'we', 'they', 'me', 'him', 'her', 'us',
    'them', 'my', 'your', 'his', 'her', 'our', 'their', 'mine', 'yours',
    'hers', 'ours', 'theirs', 'who', 'whom', 'whose', 'which', 'what',
    'where', 'when', 'why', 'how', 'all', 'each', 'every', 'both',
    'few', 'more', 'most', 'other', 'some', 'such', 'no', 'nor',
    'not', 'only', 'own', 'same', 'so', 'than', 'too', 'very', 'just',
  };

  // 生僻词词长阈值
  static const int _rareWordLengthThreshold = 8;

  // 高频词出现次数阈值
  static const int _highFrequencyThreshold = 3;

  // 提取文本中的单词
  static List<String> extractWords(String text) {
    final cleanText = text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-zA-Z\s]'), '')
        .trim();
    
    final words = cleanText.split(RegExp(r'\s+'));
    
    return words
        .where((word) => word.isNotEmpty && !_stopWords.contains(word))
        .toList();
  }

  // 统计单词出现次数
  static Map<String, int> countWords(List<String> words) {
    final wordCount = <String, int>{};
    
    for (final word in words) {
      wordCount[word] = (wordCount[word] ?? 0) + 1;
    }
    
    return wordCount;
  }

  // 按出现次数排序
  static List<MapEntry<String, int>> sortByFrequency(Map<String, int> wordCount) {
    final entries = wordCount.entries.toList();
    entries.sort((a, b) => b.value.compareTo(a.value));
    return entries;
  }

  // 识别高频词
  static List<String> identifyHighFrequencyWords(Map<String, int> wordCount, {int? threshold}) {
    final effectiveThreshold = threshold ?? _highFrequencyThreshold;
    return wordCount.entries
        .where((entry) => entry.value >= effectiveThreshold)
        .map((entry) => entry.key)
        .toList();
  }

  // 识别生僻词
  static List<String> identifyRareWords(List<String> words) {
    final uniqueWords = words.toSet().toList();
    return uniqueWords
        .where((word) => word.length >= _rareWordLengthThreshold)
        .toList();
  }

  // 分析文本
  static AnalysisResult analyzeText(String text) {
    final words = extractWords(text);
    final wordCount = countWords(words);
    final sortedWords = sortByFrequency(wordCount);
    final highFrequencyWords = identifyHighFrequencyWords(wordCount);
    final rareWords = identifyRareWords(words);
    
    // 计算词汇统计信息
    final totalWordCount = words.length;
    final uniqueWordCount = wordCount.length;
    final lexicalDiversity = totalWordCount > 0 
        ? uniqueWordCount / totalWordCount 
        : 0.0;
    
    // 识别可能的重点词汇（高频且不是太常见的词）
    final keyWords = sortedWords
        .where((entry) => 
            entry.value >= 2 && 
            entry.key.length >= 5 &&
            !_commonWords.contains(entry.key))
        .take(20)
        .map((entry) => entry.key)
        .toList();

    return AnalysisResult(
      originalText: text,
      words: words,
      wordCounts: wordCount,
      highFrequencyWords: highFrequencyWords,
      rareWords: rareWords,
      keyWords: keyWords,
      totalWordCount: totalWordCount,
      uniqueWordCount: uniqueWordCount,
      lexicalDiversity: lexicalDiversity,
    );
  }

  // 获取单词的难度级别
  static WordDifficulty getWordDifficulty(String word) {
    final length = word.length;
    
    if (length <= 4) {
      return WordDifficulty.basic;
    } else if (length <= 6) {
      return WordDifficulty.intermediate;
    } else if (length <= 8) {
      return WordDifficulty.advanced;
    } else {
      return WordDifficulty.expert;
    }
  }

  // 常见词汇列表（用于排除高频但基础的词汇）
  static const Set<String> _commonWords = {
    'thing', 'things', 'people', 'time', 'way', 'world', 'life', 'day',
    'work', 'first', 'last', 'long', 'great', 'little', 'own', 'other',
    'good', 'woman', 'man', 'child', 'place', 'case', 'week', 'company',
    'system', 'program', 'question', 'government', 'number', 'night',
    'point', 'home', 'water', 'room', 'mother', 'area', 'money',
    'story', 'fact', 'month', 'lot', 'right', 'study', 'book', 'eye',
    'job', 'word', 'business', 'issue', 'side', 'kind', 'head',
  };
}

// 分析结果模型
class AnalysisResult {
  final String originalText;
  final List<String> words;
  final Map<String, int> wordCounts;
  final List<String> highFrequencyWords;
  final List<String> rareWords;
  final List<String> keyWords;
  final int totalWordCount;
  final int uniqueWordCount;
  final double lexicalDiversity;

  AnalysisResult({
    required this.originalText,
    required this.words,
    required this.wordCounts,
    required this.highFrequencyWords,
    required this.rareWords,
    required this.keyWords,
    required this.totalWordCount,
    required this.uniqueWordCount,
    required this.lexicalDiversity,
  });

  // 获取按频率排序的单词列表
  List<MapEntry<String, int>> get sortedWordCounts {
    return VocabularyAnalyzer.sortByFrequency(wordCounts);
  }

  // 获取单词统计摘要
  Map<String, dynamic> get summary {
    return {
      'total_words': totalWordCount,
      'unique_words': uniqueWordCount,
      'lexical_diversity': lexicalDiversity.toStringAsFixed(2),
      'high_frequency_count': highFrequencyWords.length,
      'rare_word_count': rareWords.length,
      'top_10_words': sortedWordCounts.take(10).map((e) => {
        'word': e.key,
        'count': e.value,
      }).toList(),
    };
  }
}

// 单词难度级别
enum WordDifficulty {
  basic,
  intermediate,
  advanced,
  expert,
}
```

### 单词信息服务

```dart
// 单词信息服务
class WordInfoService {
  // 本地词典缓存
  static final Map<String, WordInfo> _localDictionary = {};

  // 初始化本地词典
  static Future<void> initializeDictionary() async {
    await _loadCommonWords();
  }

  // 加载常用词汇
  static Future<void> _loadCommonWords() async {
    _localDictionary.addAll(_getCommonWordsDictionary());
  }

  // 常用词汇词典
  static Map<String, WordInfo> _getCommonWordsDictionary() {
    return {
      'algorithm': WordInfo(
        word: 'algorithm',
        phonetic: '/ˈælɡərɪðəm/',
        definition: 'a set of rules to be followed in calculations or other problem-solving operations',
        examples: [
          'The algorithm efficiently sorts large datasets.',
          'We developed a new algorithm for machine learning.'
        ],
      ),
      'interface': WordInfo(
        word: 'interface',
        phonetic: '/ˈɪntəfeɪs/',
        definition: 'a point where two systems, subjects, organizations, etc., meet and interact',
        examples: [
          'The user interface is intuitive and easy to use.',
          'The interface between the two systems needs to be optimized.'
        ],
      ),
      'database': WordInfo(
        word: 'database',
        phonetic: '/ˈdeɪtəbeɪs/',
        definition: 'a structured set of data held in a computer, especially one that is accessible in various ways',
        examples: [
          'The database stores millions of records.',
          'We need to optimize the database queries.'
        ],
      ),
      'function': WordInfo(
        word: 'function',
        phonetic: '/ˈfʌŋkʃən/',
        definition: 'an activity or purpose natural to or intended for a person or thing',
        examples: [
          'The function of the heart is to pump blood.',
          'This device has multiple functions.'
        ],
      ),
      'variable': WordInfo(
        word: 'variable',
        phonetic: '/ˈveəriəbəl/',
        definition: 'an element, feature, or factor that is liable to vary or change',
        examples: [
          'Temperature is a variable that affects the experiment.',
          'We need to control for all the variables.'
        ],
      ),
      'constant': WordInfo(
        word: 'constant',
        phonetic: '/ˈkɒnstənt/',
        definition: 'a situation that does not change',
        examples: [
          'The speed of light is a constant.',
          'There has been a constant stream of complaints.'
        ],
      ),
      'parameter': WordInfo(
        word: 'parameter',
        phonetic: '/pəˈræmɪtə/',
        definition: 'a limit or boundary which defines the scope of a particular process or activity',
        examples: [
          'We need to define the parameters of the study.',
          'The parameters have been set by the committee.'
        ],
      ),
      'framework': WordInfo(
        word: 'framework',
        phonetic: '/ˈfreɪmwɜːk/',
        definition: 'a basic structure underlying a system, concept, or text',
        examples: [
          'The framework provides a foundation for the application.',
          'We need to establish a framework for cooperation.'
        ],
      ),
      'component': WordInfo(
        word: 'component',
        phonetic: '/kəmˈpəʊnənt/',
        definition: 'a part or element of a larger whole',
        examples: [
          'The system consists of multiple components.',
          'Each component must be tested individually.'
        ],
      ),
      'implementation': WordInfo(
        word: 'implementation',
        phonetic: '/ˌɪmplɪmenˈteɪʃən/',
        definition: 'the process of putting a decision or plan into effect',
        examples: [
          'The implementation of the new policy will take time.',
          'We are responsible for the implementation phase.'
        ],
      ),
    };
  }

  // 获取单词信息
  static Future<WordInfo> getWordInfo(String word) async {
    final normalizedWord = word.toLowerCase().trim();
    
    // 先检查本地缓存
    if (_localDictionary.containsKey(normalizedWord)) {
      return _localDictionary[normalizedWord]!;
    }
    
    // 从在线API获取
    try {
      final wordInfo = await _fetchWordInfoFromApi(normalizedWord);
      _localDictionary[normalizedWord] = wordInfo;
      return wordInfo;
    } catch (e) {
      // 如果在线获取失败，返回默认信息
      return _createDefaultWordInfo(normalizedWord);
    }
  }

  // 从API获取单词信息
  static Future<WordInfo> _fetchWordInfoFromApi(String word) async {
    final response = await http.get(
      Uri.parse('https://api.dictionaryapi.dev/api/v2/entries/en/$word'),
    );
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data is List && data.isNotEmpty) {
        final entry = data[0];
        final meanings = entry['meanings'] as List?;
        
        String definition = '';
        List<String> examples = [];
        
        if (meanings != null && meanings.isNotEmpty) {
          final firstMeaning = meanings[0];
          final definitions = firstMeaning['definitions'] as List?;
          if (definitions != null && definitions.isNotEmpty) {
            final firstDef = definitions[0];
            definition = firstDef['definition'] as String? ?? '';
            
            final example = firstDef['example'];
            if (example != null) {
              examples.add(example as String);
            }
          }
        }
        
        final phonetics = entry['phonetics'] as List?;
        String phonetic = '/${word}/';
        if (phonetics != null && phonetics.isNotEmpty) {
          phonetic = (phonetics[0]['text'] as String?) ?? phonetic;
        }
        
        return WordInfo(
          word: word,
          phonetic: phonetic,
          definition: definition,
          examples: examples,
        );
      }
    }
    
    throw Exception('Word not found');
  }

  // 创建默认单词信息
  static WordInfo _createDefaultWordInfo(String word) {
    return WordInfo(
      word: word,
      phonetic: '/${word.split('').join('/')}/',
      definition: 'Definition not available',
      examples: [],
    );
  }

  // 批量获取单词信息
  static Future<List<WordInfo>> getBatchWordInfo(List<String> words) async {
    final infos = <WordInfo>[];
    
    for (final word in words) {
      final info = await getWordInfo(word);
      infos.add(info);
    }
    
    return infos;
  }

  // 搜索单词
  static Future<List<WordInfo>> searchWords(String query) async {
    final results = <WordInfo>[];
    final normalizedQuery = query.toLowerCase();
    
    for (final entry in _localDictionary.entries) {
      if (entry.key.contains(normalizedQuery) ||
          entry.value.definition.toLowerCase().contains(normalizedQuery)) {
        results.add(entry.value);
      }
    }
    
    return results;
  }
}

// 单词信息模型
class WordInfo {
  final String word;
  final String phonetic;
  final String definition;
  final List<String> examples;
  final String? origin;
  final List<String>? synonyms;
  final List<String>? antonyms;

  WordInfo({
    required this.word,
    required this.phonetic,
    required this.definition,
    this.examples = const [],
    this.origin,
    this.synonyms,
    this.antonyms,
  });

  factory WordInfo.fromJson(Map<String, dynamic> json) {
    return WordInfo(
      word: json['word'] as String,
      phonetic: json['phonetic'] as String,
      definition: json['definition'] as String,
      examples: json['examples'] != null 
          ? List<String>.from(json['examples'] as List)
          : [],
      origin: json['origin'] as String?,
      synonyms: json['synonyms'] != null 
          ? List<String>.from(json['synonyms'] as List)
          : null,
      antonyms: json['antonyms'] != null 
          ? List<String>.from(json['antonyms'] as List)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'word': word,
      'phonetic': phonetic,
      'definition': definition,
      'examples': examples,
      'origin': origin,
      'synonyms': synonyms,
      'antonyms': antonyms,
    };
  }
}
```

### 词汇难度评估

```dart
// 词汇难度评估服务
class VocabularyDifficultyService {
  // 基于词长的难度评分
  static double getLengthBasedDifficulty(String word) {
    final length = word.length;
    
    if (length <= 4) return 0.2;
    if (length <= 6) return 0.4;
    if (length <= 8) return 0.6;
    if (length <= 10) return 0.8;
    return 0.95;
  }

  // 基于词频的难度评分
  static double getFrequencyBasedDifficulty(int frequency, int maxFrequency) {
    if (maxFrequency == 0) return 0.5;
    return (frequency / maxFrequency).clamp(0.0, 1.0) * 0.3;
  }

  // 计算综合难度分数
  static double calculateDifficultyScore(String word, int frequency, int maxFrequency) {
    final lengthScore = getLengthBasedDifficulty(word);
    final frequencyScore = getFrequencyBasedDifficulty(frequency, maxFrequency);
    
    // 词长权重0.7，词频权重0.3
    return lengthScore * 0.7 + frequencyScore * 0.3;
  }

  // 获取难度级别
  static WordDifficultyLevel getDifficultyLevel(double score) {
    if (score < 0.3) return WordDifficultyLevel.beginner;
    if (score < 0.5) return WordDifficultyLevel.elementary;
    if (score < 0.7) return WordDifficultyLevel.intermediate;
    if (score < 0.85) return WordDifficultyLevel.advanced;
    return WordDifficultyLevel.expert;
  }

  // 评估词汇列表难度
  static List<VocabularyAssessment> assessVocabulary(
    Map<String, int> wordCounts,
  ) {
    final maxFrequency = wordCounts.values.isEmpty 
        ? 1 
        : wordCounts.values.reduce((a, b) => a > b ? a : b);
    
    final assessments = <VocabularyAssessment>[];
    
    for (final entry in wordCounts.entries) {
      final difficultyScore = calculateDifficultyScore(
        entry.key,
        entry.value,
        maxFrequency,
      );
      
      assessments.add(VocabularyAssessment(
        word: entry.key,
        frequency: entry.value,
        difficultyScore: difficultyScore,
        difficultyLevel: getDifficultyLevel(difficultyScore),
      ));
    }
    
    // 按难度排序
    assessments.sort((a, b) => b.difficultyScore.compareTo(a.difficultyScore));
    
    return assessments;
  }
}

// 词汇评估模型
class VocabularyAssessment {
  final String word;
  final int frequency;
  final double difficultyScore;
  final WordDifficultyLevel difficultyLevel;

  VocabularyAssessment({
    required this.word,
    required this.frequency,
    required this.difficultyScore,
    required this.difficultyLevel,
  });

  String get difficultyLabel {
    switch (difficultyLevel) {
      case WordDifficultyLevel.beginner:
        return '入门';
      case WordDifficultyLevel.elementary:
        return '基础';
      case WordDifficultyLevel.intermediate:
        return '中级';
      case WordDifficultyLevel.advanced:
        return '高级';
      case WordDifficultyLevel.expert:
        return '专家';
    }
  }
}

// 难度级别
enum WordDifficultyLevel {
  beginner,
  elementary,
  intermediate,
  advanced,
  expert,
}
```

## 功能模块

### 1. 文本处理模块
- 文本清洗与标准化
- 分词与词性识别
- 停用词过滤
- 特殊字符处理

### 2. 词汇统计模块
- 单词出现次数统计
- 词频排序与分析
- 词汇覆盖率计算
- 词汇多样性评估

### 3. 词汇识别模块
- 高频词识别算法
- 生僻词检测机制
- 重点词汇提取
- 词汇难度分级

### 4. 词典服务模块
- 单词音标获取
- 多义项解释
- 例句与用法
- 同义词反义词

### 5. 难度评估模块
- 基于词长的难度评估
- 基于词频的难度评估
- 综合难度评分
- 分级学习建议

## 最佳实践

### 1. 性能优化
- 使用缓存机制减少重复计算
- 实现增量分析，只处理新内容
- 考虑使用异步处理，避免阻塞主线程

### 2. 准确性提升
- 集成在线词典API提高释义准确性
- 实现上下文感知的词义判断
- 定期更新词汇库和词频数据

### 3. 用户体验
- 提供实时词汇分析反馈
- 支持批量词汇操作
- 实现个性化词汇推荐

### 4. 离线支持
- 预加载常用词汇词典
- 缓存最近查询的单词信息
- 支持离线文本分析

## 集成指南

### 1. 依赖配置

```yaml
dependencies:
  http: ^0.13.5
  json_annotation: ^4.6.0
  provider: ^6.0.5
  shared_preferences: ^2.0.0
```

### 2. 服务初始化

```dart
// 在main.dart中初始化
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 初始化词典服务
  await WordInfoService.initializeDictionary();
  
  runApp(MyApp());
}
```

### 3. 测试建议

- 测试不同类型文本的分析效果
- 测试不同长度文本的处理性能
- 测试词汇识别的准确性
- 测试离线模式下的功能可用性

## 数据模型

### 1. 分析结果模型

```dart
class AnalysisResult {
  final String originalText;
  final List<String> words;
  final Map<String, int> wordCounts;
  final List<String> highFrequencyWords;
  final List<String> rareWords;
  final List<String> keyWords;
  final int totalWordCount;
  final int uniqueWordCount;
  final double lexicalDiversity;
  
  // 获取按频率排序的单词列表
  List<MapEntry<String, int>> get sortedWordCounts {
    return VocabularyAnalyzer.sortByFrequency(wordCounts);
  }
}
```

### 2. 单词信息模型

```dart
class WordInfo {
  final String word;
  final String phonetic;
  final String definition;
  final List<String> examples;
  final String? origin;
  final List<String>? synonyms;
  final List<String>? antonyms;
}
```

### 3. 词汇评估模型

```dart
class VocabularyAssessment {
  final String word;
  final int frequency;
  final double difficultyScore;
  final WordDifficultyLevel difficultyLevel;
  
  String get difficultyLabel {
    switch (difficultyLevel) {
      case WordDifficultyLevel.beginner: return '入门';
      case WordDifficultyLevel.elementary: return '基础';
      case WordDifficultyLevel.intermediate: return '中级';
      case WordDifficultyLevel.advanced: return '高级';
      case WordDifficultyLevel.expert: return '专家';
    }
  }
}
```

## 核心算法

### 1. 词频统计算法
- 使用哈希表进行高效计数
- 时间复杂度：O(n)，其中n是文本长度

### 2. 高频词识别算法
- 基于阈值的筛选方法
- 考虑词频分布的统计方法

### 3. 生僻词检测算法
- 基于词长的启发式方法
- 基于词频数据库的对比方法

### 4. 词汇难度评估算法
- 综合考虑词长、词频等因素
- 建立词汇难度分级体系

## 推荐词典API

### 1. Free Dictionary API
- 免费使用
- 无需API密钥
- 提供单词定义、音标、例句

### 2. Oxford Dictionary API
- 权威的词典数据
- 需要API密钥
- 提供丰富的词汇信息

### 3. Merriam-Webster API
- 专业的美式英语词典
- 需要API密钥
- 提供发音音频

## 核心功能实现

### 1. 文本分析功能

```dart
// 分析文本并显示结果
void analyzeText(String text) async {
  setState(() {
    isLoading = true;
  });
  
  final result = VocabularyAnalyzer.analyzeText(text);
  
  setState(() {
    analysisResult = result;
    highFrequencyWords = result.highFrequencyWords;
    rareWords = result.rareWords;
    wordCounts = result.wordCounts;
    isLoading = false;
  });
}
```

### 2. 单词信息展示

```dart
// 展示单词信息
void showWordInfo(String word) async {
  final wordInfo = await WordInfoService.getWordInfo(word);
  
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(word),
      subtitle: Text(wordInfo.phonetic),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('释义: ${wordInfo.definition}'),
          if (wordInfo.examples.isNotEmpty) ...[
            SizedBox(height: 8),
            Text('例句:'),
            ...wordInfo.examples.map((e) => Text('- $e')),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('关闭'),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            addToWordList(word);
          },
          child: Text('添加到单词库'),
        ),
      ],
    ),
  );
}
```

### 3. 词汇难度分析

```dart
// 分析词汇难度
List<VocabularyAssessment> assessVocabularyDifficulty() {
  return VocabularyDifficultyService.assessVocabulary(wordCounts);
}

// 显示难度分布
Widget buildDifficultyChart(List<VocabularyAssessment> assessments) {
  final byLevel = <WordDifficultyLevel, List<VocabularyAssessment>>{};
  
  for (final assessment in assessments) {
    byLevel.putIfAbsent(assessment.difficultyLevel, () => []);
    byLevel[assessment.difficultyLevel]!.add(assessment);
  }
  
  return Column(
    children: WordDifficultyLevel.values.map((level) {
      final words = byLevel[level] ?? [];
      return ListTile(
        title: Text('${level.toString().split('.').last} (${words.length}词)'),
        subtitle: LinearProgressIndicator(
          value: words.length / assessments.length,
        ),
      );
    }).toList(),
  );
}
```

### 4. 批量词汇处理

```dart
// 批量获取词汇信息
Future<List<WordInfo>> getBatchWordInfo(List<String> words) async {
  setState(() {
    isLoading = true;
  });
  
  final infos = await WordInfoService.getBatchWordInfo(words);
  
  setState(() {
    wordInfos = infos;
    isLoading = false;
  });
  
  return infos;
}
```
