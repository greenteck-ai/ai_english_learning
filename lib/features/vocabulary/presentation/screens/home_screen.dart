/// 首页屏幕
/// 
/// 应用的主页面，包含底部导航栏和三个平级页面
import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:ai_english_learning/app/routes.dart';

/// 首页屏幕
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isDrawerOpen = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: _currentIndex == 0 ? _buildAppBar(context) : _buildSimpleAppBar(),
      endDrawer: _currentIndex == 0 ? Drawer(
        width: MediaQuery.of(context).size.width * 0.75,
        child: Container(
          color: Colors.white,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              const DrawerHeader(
                decoration: BoxDecoration(
                  color: Colors.white,
                ),
                child: Text('目录', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('章节记录', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 16),
                    const Text('• 第1章：基础词汇', style: TextStyle(fontSize: 16)),
                    const SizedBox(height: 8),
                    const Text('• 第2章：进阶表达', style: TextStyle(fontSize: 16)),
                    const SizedBox(height: 8),
                    const Text('• 第3章：场景对话', style: TextStyle(fontSize: 16)),
                    const SizedBox(height: 24),
                    const Text('重点单词', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 16),
                    const Text('• important', style: TextStyle(fontSize: 16)),
                    const SizedBox(height: 8),
                    const Text('• vocabulary', style: TextStyle(fontSize: 16)),
                    const SizedBox(height: 8),
                    const Text('• pronunciation', style: TextStyle(fontSize: 16)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ) : null,
      onEndDrawerChanged: (isOpen) {
        setState(() {
          _isDrawerOpen = isOpen;
        });
      },
      body: Stack(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            transform: Matrix4.translationValues(
              _isDrawerOpen ? -MediaQuery.of(context).size.width * 0.25 : 0,
              0,
              0,
            ),
            child: _buildBody(),
          ),
          // 将底部导航栏放在Stack中，实现悬浮效果
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            bottom: 20,
            left: _isDrawerOpen ? -MediaQuery.of(context).size.width * 0.25 : 0,
            right: _isDrawerOpen ? MediaQuery.of(context).size.width * 0.25 : 0,
            child: _buildBottomNavigationBar(),
          ),
        ],
      ),
    );
  }

  /// 构建主页应用栏
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: Container(
        margin: const EdgeInsets.only(left: 24),
        child: GestureDetector(
          onTap: () => Navigator.pushNamed(context, AppRoutes.camera),
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 6,
                  spreadRadius: 0,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Image.asset('assets/icons/camera.png', width: 40, height: 40),
            ),
          ),
        ),
      ),
      title: const SizedBox(),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 16),
          child: GestureDetector(
            onTap: () => _navigateToSearch(context),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 6,
                    spreadRadius: 0,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Image.asset('assets/icons/search.png', width: 24, height: 24),
              ),
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.only(right: 24),
          child: GestureDetector(
            onTap: () => _showDrawer(context),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 6,
                    spreadRadius: 0,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Image.asset('assets/icons/menu-burger.png', width: 24, height: 24),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 构建简单应用栏（用于单词库和我的页面）
  PreferredSizeWidget _buildSimpleAppBar() {
    String title;
    switch (_currentIndex) {
      case 1:
        title = '单词库';
        break;
      case 2:
        title = '我的';
        break;
      default:
        title = 'AI英语学习';
    }
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      title: Text(title),
    );
  }

  /// 构建页面主体
  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return _buildHomePage();
      case 1:
        return _buildWordListPage();
      case 2:
        return _buildProfilePage();
      default:
        return _buildHomePage();
    }
  }

  /// 构建主页页面
  Widget _buildHomePage() {
    return Container(
      color: Colors.white,
      child: const Center(
        child: Text('欢迎使用AI英语学习应用'),
      ),
    );
  }

  /// 构建单词库页面
  Widget _buildWordListPage() {
    return Container(
      color: Colors.white,
      child: const Center(
        child: Text('单词库页面'),
      ),
    );
  }

  /// 构建个人中心页面
  Widget _buildProfilePage() {
    return Container(
      color: Colors.white,
      child: const Center(
        child: Text('个人中心页面'),
      ),
    );
  }

  /// 构建底部导航栏
  Widget _buildBottomNavigationBar() {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // 弧形椭圆背景 - 半透明效果（只包含三个导航图标）
            Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                color: Colors.white.withOpacity(0.9),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 12,
                    spreadRadius: 0,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // 主页图标
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _currentIndex = 0;
                      });
                    },
                    child: Container(
                    width: 60,
                    height: 40,
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/icons/home.png',
                      width: 24,
                      height: 24,
                      color: _currentIndex == 0 ? Colors.black : Colors.grey[500],
                    ),
                  ),
                  ),
                  
                  // 单词库图标
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _currentIndex = 1;
                      });
                    },
                    child: Container(
                    width: 60,
                    height: 40,
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/icons/document-signed.png',
                      width: 24,
                      height: 24,
                      color: _currentIndex == 1 ? Colors.black : Colors.grey[500],
                    ),
                  ),
                  ),
                  
                  // 我的图标
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _currentIndex = 2;
                      });
                    },
                    child: Container(
                    width: 60,
                    height: 40,
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/icons/user.png',
                      width: 24,
                      height: 24,
                      color: _currentIndex == 2 ? Colors.black : Colors.grey[500],
                    ),
                  ),
                  ),
                ],
              ),
            ),
            
            // 右侧加号按钮
            Container(
              margin: const EdgeInsets.only(left: 10),
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 10,
                    spreadRadius: 0,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.add,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 显示侧边栏
  void _showDrawer(BuildContext context) {
    _scaffoldKey.currentState?.openEndDrawer();
  }

  /// 跳转到搜索页面
  void _navigateToSearch(BuildContext context) {
    Navigator.pushNamed(context, AppRoutes.search);
  }
}