/// 单词模型
/// 
/// 定义单词的基本属性，包括单词、音标、释义、出现次数等
class Word {
  final String word;
  final String? phonetic;
  final String? definition;
  final int occurrenceCount;
  final bool isFavorite;
  final DateTime? addedAt;

  Word({
    required this.word,
    this.phonetic,
    this.definition,
    this.occurrenceCount = 0,
    this.isFavorite = false,
    this.addedAt,
  });

  /// 从映射创建 Word 实例
  factory Word.fromMap(Map<String, dynamic> map) {
    return Word(
      word: map['word'] ?? '',
      phonetic: map['phonetic'],
      definition: map['definition'],
      occurrenceCount: map['occurrence_count'] ?? 0,
      isFavorite: map['is_favorite'] ?? false,
      addedAt: map['added_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['added_at'])
          : null,
    );
  }

  /// 转换为映射
  Map<String, dynamic> toMap() {
    return {
      'word': word,
      'phonetic': phonetic,
      'definition': definition,
      'occurrence_count': occurrenceCount,
      'is_favorite': isFavorite,
      'added_at': addedAt?.millisecondsSinceEpoch,
    };
  }

  /// 创建副本并更新指定属性
  Word copyWith({
    String? word,
    String? phonetic,
    String? definition,
    int? occurrenceCount,
    bool? isFavorite,
    DateTime? addedAt,
  }) {
    return Word(
      word: word ?? this.word,
      phonetic: phonetic ?? this.phonetic,
      definition: definition ?? this.definition,
      occurrenceCount: occurrenceCount ?? this.occurrenceCount,
      isFavorite: isFavorite ?? this.isFavorite,
      addedAt: addedAt ?? this.addedAt,
    );
  }
}
