import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app/routes.dart';
import 'app/app_state.dart';
import 'features/vocabulary/presentation/screens/home_screen.dart';
import 'features/camera_scan/presentation/screens/camera_screen.dart';
import 'features/vocabulary/presentation/screens/analyze_screen.dart';
import 'features/wordlist/presentation/screens/word_list_screen.dart';
import 'features/settings/presentation/screens/settings_screen.dart';
import 'features/search/presentation/screens/search_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AppState(),
      child: MaterialApp(
        title: 'AI英语学习',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        initialRoute: AppRoutes.home,
        routes: {
          AppRoutes.home: (context) => const HomeScreen(),
          AppRoutes.camera: (context) => const CameraScreen(),
          AppRoutes.analyze: (context) => const AnalyzeScreen(),
          AppRoutes.wordlist: (context) => const WordListScreen(),
          AppRoutes.settings: (context) => const SettingsScreen(),
          AppRoutes.search: (context) => const SearchScreen(),
        },
      ),
    );
  }
}
