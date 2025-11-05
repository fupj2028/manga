import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/comic_book.dart';
import '../providers/provider_reader_state.dart';
import '../services/battery_service.dart';
import 'ui_reader_topbar.dart';
import 'ui_reader_bottombar.dart';
import 'ui_reader_imageview.dart';

class ReaderScreen extends StatefulWidget {
  final ComicBook comic;
  const ReaderScreen({required this.comic, super.key});

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  @override
  void initState() {
    super.initState();
    // 进入沉浸
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    // 启动电量监听
    BatteryService().start();
  }

  @override
  void dispose() {
    // 恢复系统栏
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body:ChangeNotifierProvider(
      create: (_) => ReaderState(widget.comic),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: const [
            ReaderImageView(),
            ReaderTopBar(),
            ReaderBottomBar(),
          ],
        ),
      ),
    ));
  }
}