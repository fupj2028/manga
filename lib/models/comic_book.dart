import 'dart:io';
import 'package:path/path.dart' as p;
import 'dart:convert';

class ComicBook {
  final String id;
  final String title; // 顶层文件夹名
  final String? coverPath;
  final String rootPath; // 顶层文件夹路径
  final List<Chapter> chapters; // 子文件夹→章节
  final DateTime addedDate;

  ComicBook({
    required this.id,
    required this.title,
    this.coverPath,
    required this.rootPath,
    required this.chapters,
    required this.addedDate,
  });

  int get chapterCount => chapters.length;

  int get totalPageCount => chapters.fold<int>(0,
        (sum, chap) => sum + chap.pageCount,
      );
  /* 工厂：只扫顶层目录，子目录→章节 */
  factory ComicBook.fromDirectory(Directory rootDir) {
    final chapters = <Chapter>[];
    // ① 先把自己（根）当成第 0 章（可选）
    final rootImgs = _imagesIn(rootDir);
    if (rootImgs.isNotEmpty) {
      chapters.add(Chapter(
        title: '本篇',
        dirPath: rootDir.path,
        pagePaths: rootImgs,
      ));
    }
    // ② 子文件夹→章节
    final subDirs = rootDir
        .listSync()
        .whereType<Directory>()
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    for (final d in subDirs) {
      final imgs = _imagesIn(d);
      if (imgs.isNotEmpty) {
        chapters.add(Chapter(
          title: p.basename(d.path),
          dirPath: d.path,
          pagePaths: imgs,
        ));
      }
    }

    // ③ 封面=第 0 章第 1 张
    final cover = chapters
        .firstWhere(
          (c) => c.pagePaths.isNotEmpty,
          orElse: () => Chapter(title: '', dirPath: '', pagePaths: []),
        )
        .pagePaths
        .firstOrNull;   // Dart 2.15+ 的扩展

    return ComicBook(
      id: rootDir.path.hashCode.toString(),
      title: p.basename(rootDir.path),
      coverPath: cover,
      rootPath: rootDir.path,
      chapters: chapters,
      addedDate: DateTime.now(),
    );
  }

  /* 工具：扫一层目录，返回图片路径（已排序） */
  static List<String> _imagesIn(Directory dir) => dir
      .listSync(recursive: false)
      .whereType<File>()
      .where((f) => isImage(f.path))
      .map((f) => f.path)
      .toList()
    ..sort();

  static bool isImage(String path) {
    final ext = p.extension(path).toLowerCase();
    return ['.jpg', '.jpeg', '.png', '.webp', '.bmp'].contains(ext);
  }

    /* 转换为 Map */
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'coverPath': coverPath,
      'rootPath': rootPath,
      'chapters': jsonEncode(chapters.map((c) => c.toMap()).toList()),
      'addedDate': addedDate.toIso8601String(),
    };
  }

    /* 从 Map 还原 */
  factory ComicBook.fromMap(Map<String, dynamic> map) {
    return ComicBook(
      id: map['id'],
      title: map['title'],
      coverPath: map['coverPath'],
      rootPath: map['rootPath'],
      chapters: (jsonDecode(map['chapters']) as List)
        .map((e) => Chapter.fromMap(e as Map<String, dynamic>))
        .toList(),
      addedDate: DateTime.parse(map['addedDate']),
    );
  }

}



/* 章节模型 */
class Chapter {
  final String title;
  final String dirPath;
  final List<String> pagePaths; // 图片全路径，已排序

  Chapter({
    required this.title,
    required this.dirPath,
    required this.pagePaths,
  });

  int get pageCount => pagePaths.length;

    /* 转换为 Map */
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'dirPath': dirPath,
      'pagePaths': pagePaths,
    };
  }

    /* 从 Map 还原 */
  factory Chapter.fromMap(Map<String, dynamic> map) {
    return Chapter(
      title: map['title'],
      dirPath: map['dirPath'],
      pagePaths: List<String>.from(map['pagePaths']),
    );
  }

}