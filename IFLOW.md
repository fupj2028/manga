# iFlow CLI - 漫画应用项目文档

## 项目概述

这是一个基于 Flutter 开发的本地漫画阅读器应用，专为管理和阅读本地存储的漫画文件而设计。应用支持扫描设备上的漫画文件夹，以网格形式展示漫画封面，并提供搜索功能。

### 主要功能
- 自动扫描设备上的漫画文件夹（包含5张以上图片的文件夹会被识别为漫画）
- 网格化展示漫画封面和基本信息
- 实时搜索功能
- 手动导入漫画文件夹
- 支持多种图片格式：JPG、JPEG、PNG、WebP、BMP

### 技术栈
- **框架**: Flutter (Dart)
- **状态管理**: Provider
- **依赖注入**: 无（使用 Provider 进行状态管理）
- **UI 框架**: Material Design
- **平台**: 跨平台（Android、iOS、Windows、macOS、Linux）

## 项目结构

```
lib/
├── main.dart                    # 应用入口，初始化 Provider
├── models/
│   └── comic_book.dart         # 漫画数据模型，定义 ComicBook 类和工厂方法
├── providers/
│   └── comic_provider.dart     # 状态管理，处理漫画列表、搜索、扫描等逻辑
├── screens/
│   └── library_screen.dart     # 主界面，展示漫画库和搜索功能
└── services/
    └── comic_scanner_service.dart  # 扫描服务，处理权限请求和文件扫描
```

## 核心依赖

### 主要依赖
- `flutter`: Flutter SDK
- `provider`: ^6.1.2 - 状态管理
- `path_provider`: ^2.1.3 - 文件路径管理
- `permission_handler`: ^11.3.1 - 权限管理
- `file_picker`: ^10.3.3 - 文件选择器
- `device_info_plus`: ^10.0.1 - 设备信息获取
- `archive`: ^3.6.1 - ZIP/CBZ 文件处理
- `cached_network_image`: ^3.4.1 - 网络图片缓存

### 开发依赖
- `flutter_test`: Flutter 测试框架
- `flutter_lints`: ^5.0.0 - 代码规范检查

## 构建和运行

### 环境要求
- Flutter SDK: ^3.9.2
- Dart SDK: ^3.9.2
- Android Studio / Xcode（对应平台）

### 常用命令

```bash
# 获取依赖
flutter pub get

# 运行应用（调试模式）
flutter run

# 构建 APK（Android）
flutter build apk

# 构建 App Bundle（Android）
flutter build appbundle

# 构建 iOS 应用
flutter build ios

# 运行测试
flutter test

# 代码规范检查
flutter analyze
```

### 开发环境配置
1. 确保已安装 Flutter SDK 和 Dart SDK
2. 配置 Android 开发环境（Android Studio、Android SDK）
3. 配置 iOS 开发环境（Xcode，仅限 macOS）
4. 运行 `flutter doctor` 检查环境配置

## 开发规范

### 代码风格
- 遵循 Flutter 官方代码风格指南
- 使用 `flutter_lints` 进行代码规范检查
- 文件命名使用下划线分隔（snake_case）
- 类名使用大驼峰命名法（PascalCase）
- 变量和函数名使用小驼峰命名法（camelCase）

### 项目架构
- **MVP 架构**: Model-View-Provider 模式
- **状态管理**: 使用 Provider 进行状态管理
- **数据流**: 单向数据流，Provider 管理应用状态
- **文件组织**: 按功能模块划分目录（models、providers、screens、services）

### 编码实践
- 使用强类型，避免使用 `dynamic`
- 添加适当的错误处理和异常捕获
- 使用异步编程处理文件 I/O 操作
- 遵循 Flutter 的 widget 构建最佳实践

## 权限管理

应用需要以下权限：
- **Android 13+**: 照片权限 (`Permission.photos`)
- **Android 11-12**: 外部存储管理权限 (`Permission.manageExternalStorage`)
- **Android 10 及以下**: 存储权限 (`Permission.storage`)

权限请求逻辑在 `ComicScannerService._requestPermission()` 中实现。

## 扫描逻辑

1. **权限检查**: 首先检查并请求必要的存储权限
2. **获取可访问目录**: 获取应用文档目录和外部存储目录
3. **递归扫描**: 扫描所有子目录，查找包含5张以上图片的文件夹
4. **创建漫画对象**: 对每个符合条件的文件夹创建 `ComicBook` 对象
5. **返回结果**: 返回扫描到的漫画列表

## 界面设计

### 主界面 (LibraryScreen)
- **AppBar**: 标题和刷新按钮
- **搜索栏**: 实时搜索漫画
- **漫画网格**: 2列网格展示漫画封面
- **悬浮按钮**: 手动导入漫画文件夹

### 漫画卡片
- 显示漫画封面（第一张图片）
- 显示漫画标题
- 显示总页数
- 点击可进入阅读器（待实现）

## 待实现功能

- 漫画阅读器界面
- 阅读进度保存
- 书签功能
- 阅读设置（翻页模式、缩放等）
- 漫画分类和标签
- 阅读历史记录
- 数据导出/导入功能

## 注意事项

- 应用目前仅支持文件夹形式的漫画
- 每个漫画文件夹需要包含至少5张图片才能被识别
- 支持常见的图片格式：JPG、JPEG、PNG、WebP、BMP
- 应用会自动扫描设备上的漫画，但受限于权限和存储访问限制