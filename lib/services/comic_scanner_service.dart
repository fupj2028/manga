import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/comic_book.dart';

class ComicScannerService {
  static Future<List<ComicBook>> scanForComics() async {
    if (!await _requestPermission()) return [];
    final dirs = await _getAccessibleDirs();
    final List<ComicBook> comics = [];
    for (final d in dirs) {
      comics.addAll(await _scanFolderComics(d));
    }
    return comics;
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

  static Future<List<Directory>> _getAccessibleDirs() async {
    List<Directory> list = [];
    list.add(await getApplicationDocumentsDirectory());
    final ext = await getExternalStorageDirectory();
    if (ext != null) list.add(ext);
    return list;
  }

  static Future<List<ComicBook>> _scanFolderComics(Directory root) async {
    final comics = <ComicBook>[];
    await for (final e in root.list(recursive: true)) {
      if (e is Directory) {
        final files =
            e.listSync().whereType<File>().where((f) => _isImage(f.path)).length;
        if (files > 5) comics.add(ComicBook.fromDirectory(e));
      }
    }
    return comics;
  }

  static bool _isImage(String path) => ComicBook.isImage(path);
}