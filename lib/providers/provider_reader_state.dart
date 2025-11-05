import 'package:flutter/material.dart';
import 'package:manga/models/comic_book.dart';

class ReaderState extends ChangeNotifier {
  final ComicBook comic;
  ReaderState(this.comic);
  final PageController pageCtrl = PageController();

  /* -------------------- 基本状态 -------------------- */
  int _chapter = 0;
  int _page = 0;
  double _scale = 1.0;
  bool _showUI = true;

  /* -------------------- getter -------------------- */
  int get chapter => _chapter;
  int get page => _page;
  double get scale => _scale;
  bool get showUI => _showUI;

  /* -------------------- setter -------------------- */
  set page(int v) {
    _page = v;
    notifyListeners();
  }

  set scale(double v) {
    _scale = v;
    notifyListeners();
  }

  set showUI(bool v) {
    _showUI = v;
    notifyListeners();
  }

  /* -------------------- 业务动作 -------------------- */
  void jumpToChapter(int idx) {
    _chapter = idx;
    _page = 0;
    notifyListeners();
  }
  void jumpToPage(int page) {
  _page = page;
  notifyListeners();
}

  List<String> get currentPages => comic.chapters[_chapter].pagePaths;
  int get currentPageCount => comic.chapters[_chapter].pageCount;
}