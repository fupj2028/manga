import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import '../models/comic_book.dart';
import '../providers/comic_provider.dart';
// import 'package:flutter_isolate/flutter_isolate.dart';
// import '../isolate/scan_task.dart';
import 'package:flutter/foundation.dart'; // compute 在这里
import 'reader_screen.dart';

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
      // appBar: AppBar(
      //   title: const Text('本地漫画'),
      //   actions: [
      //     IconButton(icon: const Icon(Icons.refresh), onPressed: provider.scan),
      //   ],
      // ),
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
          MaterialPageRoute(builder: (_) => ReaderScreen(comic: c)),
          // ReaderRoute(builder: (_) => ReaderScreen(comic: c),),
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
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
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
              ),
            ),
          ],
        ),
      ),
    );
  }

  /* ========== 仅保留文件夹导入 ========== */
  Future<void> _pickFolder() async {
    final String? path = await FilePicker.platform.getDirectoryPath();
    if (path == null) return;
    if (!mounted) return;

    // ① 立即退出文件管理器 + 显示转圈
    Provider.of<ComicProvider>(context, listen: false).setScanning(true);
    Provider.of<ComicProvider>(context, listen: false).addPlaceholder(path);

    // ② 后台扫描（compute 自动走 isolate）

    final comic = await compute(scanFolder, path);

    if (!mounted) return;
    Provider.of<ComicProvider>(context, listen: false)
      ..replacePlaceholder(comic)
      ..setScanning(false);
  }
}
