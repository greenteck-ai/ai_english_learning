/// 应用状态管理
/// 
/// 管理应用的全局状态，包括深色模式、用户信息、单词列表等
import 'package:flutter/material.dart';
import '../features/vocabulary/domain/models/word_model.dart';

class AppState extends ChangeNotifier {
  bool _isDarkMode = false;
  String? _currentUser;
  List<Word> _wordList = [];
  
  bool get isDarkMode => _isDarkMode;
  String? get currentUser => _currentUser;
  List<Word> get wordList => _wordList;
  
  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }
  
  void setUser(String user) {
    _currentUser = user;
    notifyListeners();
  }
  
  void updateWordList(List<Word> words) {
    _wordList = words;
    notifyListeners();
  }
  
  void addWord(Word word) {
    _wordList.add(word);
    notifyListeners();
  }
  
  void removeWord(String word) {
    _wordList.removeWhere((w) => w.word == word);
    notifyListeners();
  }
}
