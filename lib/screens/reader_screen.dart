import 'dart:async';
import 'dart:io';
import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:manga/models/reader_config.dart';
import 'package:provider/provider.dart';
import '../models/comic_book.dart';
// import '../utils/system_ui.dart';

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
  int _currentPage = 0;

  bool _showUI = true; // 单击切换显隐
  // late Timer _timeTimer; // 每秒刷新时间
  String _currentTime = ''; // 右上角时间
  final Battery _battery = Battery();
  int _batteryLevel = 50;
  BatteryState _batteryState = BatteryState.full;

  /* -------------------- 生命周期 -------------------- */
  @override
  void initState() {
    super.initState();
    // 监听翻页，更新滑块
    _pageCtrl.addListener(() {
      _currentPage = _pageCtrl.page!.round();
      setState(() {}); // 刷新 UI
    });
    _readTime();
    Timer.periodic(const Duration(minutes: 1), (_) => _readTime());
    _readBattery(); // 立即读一次
    _battery.onBatteryStateChanged.listen((s) => _readBattery()); // 监听变化
    // SystemUiSmooth.enterReader();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    // SystemUiSmooth.exitReader();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _pageCtrl.dispose();
    super.dispose();
  }

  void _readTime() {
    //获取当前时间时分
    final now = DateTime.now();
    _currentTime =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    if (mounted) setState(() {});
  }

  Future<void> _readBattery() async {
    _batteryLevel = await _battery.batteryLevel;
    _batteryState = await _battery.batteryState;
    if (mounted) setState(() {});
  }

  /* -------------------- 构建 -------------------- */
  @override
  Widget build(BuildContext context) {
    final pages = widget.comic.chapters[_currentChapter].pagePaths;

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () => setState(() => _showUI = !_showUI),
        child: Stack(
          children: [
            /* ---------- 图片层 ---------- */
            _buildImageLayer(pages),

            if (_showUI) _buildTopBar(),
            /* ---------- 进度条 ---------- */
            if (_showUI) _buildBottomControls(pages),
          ],
        ),
      ),
    );
  }

  /* -------------------- 图片层：翻页 + 缩放 -------------------- */
  Widget _buildVerticalScroll(List<String> pages) {
    return ListView.builder(
      controller: _pageCtrl, // 仍可用 jumpToPage
      addAutomaticKeepAlives: false,
      addRepaintBoundaries: false,
      itemCount: pages.length,
      itemBuilder: (_, i) => _buildImage(pages[i]), // 只建当前屏 + 前后几屏
      cacheExtent: 5 * MediaQuery.of(context).size.width, // 预加载前后 3 屏（可调）
    );
  }

  Widget _buildHorizontalPage(List<String> pages) {
    return PageView.builder(
      controller: _pageCtrl,
      scrollDirection: Axis.horizontal,
      itemCount: pages.length,
      itemBuilder: (_, i) => _buildImage(pages[i]),
    );
  }

  Widget _buildImage(String path) {
    return GestureDetector(
      onDoubleTap: _onDoubleTap,
      onScaleUpdate: _onScaleUpdate,
      onScaleEnd: _onScaleEnd,
      child: Transform.scale(
        scale: _scale,
        alignment: Alignment.center,
        child: Image.file(
          File(path),
          fit: BoxFit.contain,
          width: double.infinity,
          cacheWidth: MediaQuery.of(context).size.width.toInt(), 
        ),
      ),
    );
  }

  Widget _buildImageLayer(List<String> pages) {
    final axis = context.watch<ReaderConfig>().axis;
    return axis == Axis.vertical
        ? _buildVerticalScroll(pages) // 卷轴
        : _buildHorizontalPage(pages); // 横向翻页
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

  /* -------------------- 顶部信息栏 -------------------- */
  Widget _buildTopBar() {
    return Align(
      alignment: Alignment.topCenter,
      child: Container(
        height: 56,
        color: Colors.black54,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // 左侧：章节标题
            Expanded(
              child: Text(
                widget.comic.chapters[_currentChapter].title,
                style: const TextStyle(color: Colors.white, fontSize: 18),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // 右侧：时间和电量
            Row(
              children: [
                Text(
                  _currentTime,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
                const SizedBox(width: 12),
                Icon(
                  _batteryState == BatteryState.charging
                      ? Icons.battery_charging_full
                      : Icons.battery_full,
                  color: Colors.white,
                  size: 20,
                ),
                // SizedBox(
                //   width: 20 * _battery,
                //   child: Container(height: 10, color: Colors.white),
                // ),
                const SizedBox(width: 4),
                Text(
                  '${_batteryLevel.toInt()}%',
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void showBottomBarOverlay(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true, // 官方「从下方划出」
    backgroundColor: Colors.transparent, // 官方「透明背景」
    builder: (_) => _buildBottomControls(widget.comic.chapters[_currentChapter].pagePaths), // 你原来的底部栏
  );
}

  /* -------------------- 底部进度条 -------------------- */
  Widget _buildBottomControls(List<String> allPages) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            height: 56,
            color: Colors.black54,
            child: Slider(
              value: _currentPage.toDouble(),
              min: 0,
              max:
                  widget.comic.chapters[_currentChapter].pageCount.toDouble() -
                  1,
              divisions: widget.comic.chapters[_currentChapter].pageCount - 1,
              onChanged: (v) => _pageCtrl.jumpToPage(v.round()),
              activeColor: Colors.white,
              inactiveColor: Colors.white24,
            ),
          ),
        ),
        /*----------------工具栏-------------------------*/
        Container(
          height: 56,
          color: Colors.black54,
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.list, color: Colors.white),
                onPressed: _showChapterDrawer,
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.settings, color: Colors.white),
                onPressed: _showSettingsDrawer,
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showChapterDrawer() {
    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              '章节',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: widget.comic.chapters.length,
              itemBuilder: (_, i) => ListTile(
                title: Text(widget.comic.chapters[i].title),
                trailing: Text('${widget.comic.chapters[i].pageCount} 页'),
                onTap: () {
                  _jumpToChapter(i);
                  Navigator.pop(context);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSettingsDrawer() {
    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              '阅读设置',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.brightness_6),
            title: const Text('亮度'),
            trailing: SizedBox(
              width: 200,
              child: Slider(
                value: 0.5, // 后续接系统亮度插件
                onChanged: (v) {}, // 占位
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.swap_horiz),
            title: const Text('阅读方向'),
            trailing: DropdownButton<Axis>(
              value: context.watch<ReaderConfig>().axis, // 当前轴
              dropdownColor: Colors.grey[800],
              onChanged: (v) => context.read<ReaderConfig>().axis = v!,
              items: const [
                DropdownMenuItem(value: Axis.horizontal, child: Text('横向')),
                DropdownMenuItem(value: Axis.vertical, child: Text('垂直卷轴')),
              ],
            ), // 占位
          ),
        ],
      ),
    );
  }

  /* -------------------- 章节跳转 ---------- */
  void _jumpToChapter(int chapterIndex) {
    setState(() => _currentChapter = chapterIndex);
    _pageCtrl.jumpToPage(0);
  }
}
