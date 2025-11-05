import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import '../models/comic_book.dart';
import '../providers/provider_comic_scanning.dart';
// import 'package:flutter_isolate/flutter_isolate.dart';
// import '../isolate/scan_task.dart';
import 'package:flutter/foundation.dart'; // compute 在这里
// import 'reader_screen.dart';
import 'ui_reader_screen.dart';
import 'package:manga/providers/provider_reader_state.dart';
import 'ui_library_comicinfo.dart';

// import 'dart:isolate';
ComicBook scanFolder(String folderPath) =>
    ComicBook.fromDirectory(Directory(folderPath));

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  LibraryScreenState createState() => LibraryScreenState();
}

class LibraryScreenState extends State<LibraryScreen> {
  final TextEditingController _controller = TextEditingController();
  // Map<String, String> pathMap = {};

  @override
  void initState() {
    super.initState();
    // 启动即自动扫描
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => Provider.of<ComicProvider>(context, listen: false).scan(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ComicProvider>(context);
    final comics = provider.search(_controller.text);
    

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // 搜索条
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration(
                hintText: '搜索漫画',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          // 漫画网格
          Expanded(child: _buildGrid(comics)),
        ],
      ),
      // 右下角：只留「导入文件夹」
      floatingActionButton: FloatingActionButton(
        tooltip: '导入文件夹',
        onPressed: provider.scanning ? null : _pickFolder,
        child: provider.scanning
            ? const CircularProgressIndicator(color: Colors.white)
            : const Icon(Icons.folder_open),
      ),
    );
  }

  Widget _buildGrid(List<ComicBook> list) {
    if (list.isEmpty) {
      return const Center(child: Text('暂无漫画，点击右下角按钮导入文件夹'));
    }
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: list.length,
      itemBuilder: (_, i) => _comicCard(list[i]),
    );
  }

  Widget _comicCard(ComicBook c) {
    return Card(
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          // MaterialPageRoute(builder: (_) => ReaderScreen(comic: c)),
          // ReaderRoute(builder: (_) => ReaderScreen(comic: c),),
          PageRouteBuilder(
      transitionsBuilder: (context, animation, secondaryAnimation, child) {

      final tween = Tween(begin: Offset(1.0, 0.0), end: Offset.zero).chain(CurveTween(curve: Curves.easeInOut));

      return SlideTransition(position: animation.drive(tween), child: child);
    },
      pageBuilder: (_, __, ___) =>  ChangeNotifierProvider( // ← 在这里才创建
            create: (_) => ReaderState(c),
            child: ReaderScreen(comic:c),
          ),
    ),
        ),
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(5), // 留出一点 Card 边距
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12), // 圆角半径
                  child: c.coverPath != null
                      ? Image.file(
                          File(c.coverPath!),
                          width: double.infinity,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          color: const Color.fromARGB(255, 175, 143, 143),
                          child: const Icon(Icons.book, size: 50),
                        ),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Expanded(
            child:Container(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
              width: MediaQuery.of(context).size.width / 2 - 50,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    c.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    '${c.chapterCount} 章 · ${c.totalPageCount} 页',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              )),
            ),
            // SizedBox(width: 35,),
            IconButton(
              icon:Icon(Icons.more_vert,size:16,color:Colors.grey),
              onPressed: () => ComicOptionSheet.show(context, c),),
          ],
        ),
      ]),
    ));
  }

  /* ========== 仅保留文件夹导入 ========== */
  Future<void> _pickFolder() async {
    final String? path = await FilePicker.platform.getDirectoryPath();
    //如果路径已加入，直接返回，否则加入路径
    
    if (path == null) return;
    if (!mounted) return;
    // if(pathMap.containsKey(path)) return;
    // pathMap[path] = path;
      if (context.read<ComicProvider>().comics.any((c) => c.rootPath == path)) return; // 相同文件夹不再导入

    // ① 立即退出文件管理器 + 显示转圈
    Provider.of<ComicProvider>(context, listen: false).setScanning(true);
    Provider.of<ComicProvider>(context, listen: false).addPlaceholder(path);

    // ② 后台扫描（compute 自动走 isolate）

    final comic = await compute(scanFolder, path);
    print('进入');
    if (!mounted) return;
    Provider.of<ComicProvider>(context, listen: false)
      ..replacePlaceholder(comic)
      ..setScanning(false);
  }
}
