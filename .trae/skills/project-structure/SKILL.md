---
name: "project-structure"
description: "Designs enterprise-level, high-cohesion, low-coupling project structure for AI English learning app. Invoke when setting up project architecture or organizing codebase modules."
---

# 项目结构设计

## 功能描述

本技能用于设计AI英语学习App的企业级项目结构，确保高内聚、低耦合、模块分明的架构设计。适用于Flutter前端和Java后端的项目初始化和代码组织。

## 项目结构模板

### 前端 (Flutter)

```
frontend/
├── lib/
│   ├── main.dart                 # 应用入口
│   ├── app/
│   │   ├── app.dart              # 应用根组件
│   │   ├── routes.dart           # 路由配置
│   │   └── theme.dart            # 主题配置
│   ├── features/
│   │   ├── camera_scan/          # 拍照扫描功能
│   │   ├── vocabulary/           # 词汇管理功能
│   │   ├── word_analysis/        # 词汇分析功能
│   │   └── user/                 # 用户相关功能
│   ├── data/
│   │   ├── models/               # 数据模型
│   │   ├── repositories/         # 数据仓库
│   │   └── providers/            # 状态管理
│   ├── domain/
│   │   ├── entities/             # 领域实体
│   │   └── usecases/             # 业务用例
│   ├── presentation/
│   │   ├── screens/              # 页面
│   │   ├── widgets/              # 组件
│   │   └── dialogs/              # 对话框
│   ├── services/
│   │   ├── api/                  # API服务
│   │   ├── storage/              # 存储服务
│   │   └── ml/                   # 机器学习服务
│   └── utils/
│       ├── constants/            # 常量
│       ├── extensions/           # 扩展方法
│       └── helpers/              # 辅助函数
├── assets/
│   ├── images/                   # 图片资源
│   ├── fonts/                    # 字体资源
│   └── translations/             # 多语言资源
└── pubspec.yaml                  # 依赖配置
```

### 后端 (Java)

```
backend/
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   ├── com/
│   │   │   │   └── aienglish/
│   │   │   │       ├── Application.java      # 应用入口
│   │   │   │       ├── config/               # 配置类
│   │   │   │       ├── controller/           # 控制器
│   │   │   │       ├── service/              # 服务层
│   │   │   │       ├── repository/           # 数据访问层
│   │   │   │       ├── entity/               # 实体类
│   │   │   │       ├── dto/                  # 数据传输对象
│   │   │   │       ├── exception/            # 异常处理
│   │   │   │       ├── util/                 # 工具类
│   │   │   │       └── ml/                   # 机器学习模块
│   │   └── resources/
│   │       ├── application.yml               # 应用配置
│   │       └── static/                       # 静态资源
│   └── test/                                 # 测试代码
├── pom.xml                                   # Maven配置
└── README.md                                 # 项目说明
```

## 模块划分说明

### 前端模块

1. **camera_scan**: 负责相机拍照、图片处理、OCR识别等功能
2. **vocabulary**: 负责单词库管理、单词标记、收藏等功能
3. **word_analysis**: 负责词汇分析、高频词识别、生僻词检测等功能
4. **user**: 负责用户认证、个人信息管理等功能

### 后端模块

1. **config**: 应用配置，包括数据库、缓存、安全等配置
2. **controller**: API接口层，处理HTTP请求和响应
3. **service**: 业务逻辑层，实现核心业务功能
4. **repository**: 数据访问层，与数据库交互
5. **entity**: 数据库实体类
6. **dto**: 数据传输对象，用于前后端数据交互
7. **exception**: 异常处理机制
8. **util**: 工具类，提供通用功能
9. **ml**: 机器学习模块，用于OCR识别和词汇分析

## 技术栈配置

### 前端
- **Flutter**: 跨平台UI框架
- **Dart**: 编程语言
- **Provider/Bloc**: 状态管理
- **HTTP**: 网络请求
- **SQLite/Hive**: 本地存储
- **Camera**: 相机功能
- **Tesseract OCR**: 文字识别

### 后端
- **Java**: 编程语言
- **Spring Boot**: 后端框架
- **Spring Security**: 安全框架
- **JPA/Hibernate**: ORM框架
- **MySQL/PostgreSQL**: 数据库
- **Maven**: 构建工具
- **TensorFlow/PyTorch**: 机器学习框架
- **Tesseract OCR**: 文字识别

## 使用指南

1. **初始化项目**: 根据上述结构创建项目目录
2. **配置依赖**: 在pubspec.yaml和pom.xml中添加所需依赖
3. **实现模块**: 按照功能模块划分实现具体功能
4. **集成测试**: 确保各模块间集成正常
5. **代码规范**: 遵循代码规范，保持代码整洁

## 最佳实践

- **高内聚**: 每个模块只负责单一功能，职责明确
- **低耦合**: 模块间通过接口通信，减少直接依赖
- **模块化**: 功能模块化，便于维护和扩展
- **分层架构**: 清晰的分层结构，便于理解和测试
- **代码复用**: 提取通用功能为工具类，提高代码复用性
- **文档完善**: 为关键模块和功能添加文档说明
