import 'dart:io';
import 'package:flutter/material.dart';
import '../models/comic_book.dart';

class ReaderScreen extends StatefulWidget {
  final ComicBook comic;
  const ReaderScreen({required this.comic, super.key});

  @override
  ReaderScreenState createState() => ReaderScreenState();
}

class ReaderScreenState extends State<ReaderScreen> {
  /* -------------------- 控制器 -------------------- */
  final PageController _pageCtrl = PageController(); // 左右翻页
  // double _currentPage = 0; // 当前页（浮点，滑块用）
  double _scale = 1.0; // 双指缩放倍数
  double _prevScale = 1.0; // 上一次缩放值（双指连续缩放）
  bool _isZoomed = false; // 是否处于放大状态
  int _currentChapter = 0;
  int _currentPageInChapter = 0;
  final List<int> _chapterStartPage = []; // 每章起始页

  /* ---------- 只算一次 ---------- */
  void _calcChapterStart() {
    _chapterStartPage.clear();
    int start = 0;
    for (final ch in widget.comic.chapters) {
      _chapterStartPage.add(start);
      start += ch.pagePaths.length;
    }
  }

  /* -------------------- 生命周期 -------------------- */
  @override
  void initState() {
    super.initState();
    _calcChapterStart();
    // 监听翻页，更新滑块
    _pageCtrl.addListener(() {
      final globalPage = _pageCtrl.page!.toInt();
      // ② 每次翻页都重新算当前章和章内页
      _currentChapter = _chapterStartPage.indexWhere(
        (start) => start <= globalPage,
      );
      _currentPageInChapter = globalPage - _chapterStartPage[_currentChapter];
      setState(() {}); // 刷新 UI
    });
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  /* -------------------- 构建 -------------------- */
  @override
  Widget build(BuildContext context) {
    // 所有图片 = 各章节图片拼在一起
    final allPages = widget.comic.chapters.expand((c) => c.pagePaths).toList();

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          /* ---------- 图片层 ---------- */
          _buildImageLayer(allPages),
          /* ---------- 进度条 ---------- */
          _buildProgress(allPages.length),
        ],
      ),
    );
  }

  /* -------------------- 图片层：翻页 + 缩放 -------------------- */
  Widget _buildImageLayer(List<String> allPages) {
    return PageView.builder(
      controller: _pageCtrl,
      itemCount: allPages.length,
      itemBuilder: (context, index) {
        return GestureDetector(
          onDoubleTap: _onDoubleTap, // 双击放大
          onScaleUpdate: _onScaleUpdate, // 双指缩放
          onScaleEnd: _onScaleEnd,
          child: Transform.scale(
            scale: _scale,
            alignment: Alignment.center,
            child: Image.file(
              File(allPages[index]),
              fit: BoxFit.contain,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
        );
      },
    );
  }

  /* -------------------- 双击放大 -------------------- */
  void _onDoubleTap() {
    setState(() {
      if (_isZoomed) {
        _scale = 1.0;
        _isZoomed = false;
      } else {
        _scale = 2.0;
        _isZoomed = true;
      }
    });
  }

  /* -------------------- 双指缩放 -------------------- */
  void _onScaleUpdate(ScaleUpdateDetails details) {
    setState(() => _scale = (_prevScale * details.scale).clamp(1.0, 4.0));
  }

  void _onScaleEnd(ScaleEndDetails details) {
    _prevScale = _scale;
    _isZoomed = _scale > 1.0;
  }

  void _jumpToChapterPage(int pageInChapter) {
    final globalIndex = _chapterStartPage[_currentChapter] + pageInChapter;
    _pageCtrl.jumpToPage(globalIndex);
  }

  /* -------------------- 底部进度条 -------------------- */
  Widget _buildProgress(int total) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        height: 56,
        color: Colors.black54,
        child: Slider(
          value: _currentPageInChapter.toDouble(),
          min: 0,
          max: widget.comic.chapters[_currentChapter].pageCount.toDouble() - 1,
          divisions: widget.comic.chapters[_currentChapter].pageCount - 1,
          onChanged: (v) => _jumpToChapterPage(v.round()),
          activeColor: Colors.white,
          inactiveColor: Colors.white24,
        ),
      ),
    );
  }
}
