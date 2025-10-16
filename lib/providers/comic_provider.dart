import 'package:flutter/material.dart';
import '../models/comic_book.dart';
import '../services/comic_scanner_service.dart';
import 'package:path/path.dart' as p;

class ComicProvider with ChangeNotifier {
  List<ComicBook> _comics = [];
  bool _loading = false;
  String? _error;
  List<ComicBook> get comics => _comics;
  bool get loading => _loading;
  String? get error => _error;
  bool _scanning = false;
  bool get scanning => _scanning;

  void setScanning(bool v) {
    _scanning = v;
    notifyListeners();
  }

  Future<void> scan() async {
    _loading = true;
    notifyListeners();
    try {
      _comics = await ComicScannerService.scanForComics();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void addComic(ComicBook c) {
    _comics.add(c);
    notifyListeners();
  }

  List<ComicBook> search(String q) => q.isEmpty
      ? _comics
      : _comics
            .where((e) => e.title.toLowerCase().contains(q.toLowerCase()))
            .toList();

  void addPlaceholder(String folderPath) {
    final placeholder = ComicBook(
      id: folderPath.hashCode.toString(),
      title: p.basename(folderPath),
      coverPath: null,
      rootPath: folderPath,
      chapters: [],
      addedDate: DateTime.now(),
    );
    _comics.add(placeholder);
    notifyListeners();
  }

  void replacePlaceholder(ComicBook real) {
    final idx = _comics.indexWhere((c) => c.id == real.id);
    if (idx != -1) _comics[idx] = real;
    notifyListeners();
  }
}
