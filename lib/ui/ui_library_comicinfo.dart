import 'package:flutter/material.dart';
import '../models/comic_book.dart';
import 'package:provider/provider.dart';
import '../providers/provider_comic_scanning.dart';

class ComicOptionSheet {
  static void show(BuildContext context, ComicBook comic) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _DeleteTile(comic: comic),
          _InfoTile(comic: comic),
        ],
      ),
    );
  }
}

class _DeleteTile extends StatelessWidget {
  final ComicBook comic;
  const _DeleteTile({required this.comic});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.delete, color: Colors.red),
      title: const Text('删除漫画'),
      onTap: () {
        // final provider = context.read<ComicProvider>();
        
        Navigator.pop(context);
        _confirmDelete(context, comic);
      },
    );
  }

  void _confirmDelete(BuildContext context, ComicBook c) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除《${c.title}》吗？'),
        actions: [
          TextButton(onPressed: Navigator.of(context).pop, child: const Text('取消')),
          TextButton(
            onPressed: () {
              // final provider = context.read<ComicProvider>();
              Navigator.of(context).pop();
              context.read<ComicProvider>().deleteComic(c.id);
            },
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final ComicBook comic;
  const _InfoTile({required this.comic});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.info),
      title: const Text('查看信息'),
      onTap: () {
        Navigator.pop(context);
        _showInfo(context, comic);
      },
    );
  }

  void _showInfo(BuildContext context, ComicBook c) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(c.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('章节数：${c.chapterCount}'),
            Text('总页数：${c.totalPageCount}'),
            Text('添加日期：${c.addedDate.toString().substring(0, 10)}'),
          ],
        ),
        actions: [
          TextButton(onPressed: Navigator.of(context).pop, child: const Text('关闭')),
        ],
      ),
    );
  }
}