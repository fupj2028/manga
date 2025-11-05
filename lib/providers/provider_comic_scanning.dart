import 'dart:io';
import 'package:flutter/material.dart';
import 'package:manga/services/comic_database_service.dart';
import '../models/comic_book.dart';
// import '../services/comic_scanner_service.dart';
import 'package:path/path.dart' as p;
import 'package:device_info_plus/device_info_plus.dart';
// import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';


class ComicProvider with ChangeNotifier {

  final ComicDatabaseService _dbService;
  ComicProvider(this._dbService);

  List<ComicBook> _comics = [];
  bool _loading = false;
  String? _error;
  List<ComicBook> get comics => _comics;
  bool get loading => _loading;
  String? get error => _error;
  bool _scanning = false;
  bool get scanning => _scanning;

  Future<void> init() async {
    _comics = await _dbService.getComics();
    notifyListeners();
  }

  void setScanning(bool v) {
    _scanning = v;
    notifyListeners();
  }

  Future<void> scan() async {
    _loading = true;
    notifyListeners();
    try {
      // _comics = await ComicScannerService.scanForComics();
      // for (final comic in newComics) {
      //   await _dbService.insertComic(comic);
      // }
      await _requestPermission();
      _comics = await _dbService.getComics();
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

  Future<void> replacePlaceholder(ComicBook real) async{
    await _dbService.insertComic(real);

    final idx = _comics.indexWhere((c) => c.id == real.id);
    //如果comic为空，则说明扫描失败，删除占位符

    // 否则替换占位符或新增真实条目
    if (idx != -1) {
      _comics[idx] = real;
    } else {
      _comics.add(real);
    }
    notifyListeners();
  }

  Future<void> deleteComic(String id) async {
  // 1. 从库删除
  await _dbService.deleteComic(id);

  // 2. 从内存删除
  _comics.removeWhere((c) => c.id == id);
  notifyListeners();
}
  static Future<bool> _requestPermission() async {
    if (Platform.isAndroid) {
      final sdk = (await DeviceInfoPlugin().androidInfo).version.sdkInt;
      PermissionStatus s;
      if (sdk >= 33) {
        s = await Permission.photos.request();
      } else if (sdk >= 30) {
        s = await Permission.manageExternalStorage.request();
      } else {
        s = await Permission.storage.request();
      }
      return s.isGranted;
    }
    return true;
  }
}
