import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/provider_reader_state.dart';
import '../utils/reader_controller.dart';
import '../setting/setting_brightness.dart';
import '../setting/setting_axis.dart';

class ReaderBottomBar extends StatelessWidget {
  const ReaderBottomBar({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ReaderState>();

    return Align(
      alignment: Alignment.bottomCenter,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: state.showUI 
        ?Column(
          key: const ValueKey('bottombar'),
          mainAxisSize: MainAxisSize.min,
          children: [Container(
            height: 56,
            color: Colors.black54,
            child: Slider(
                value: state.page.toDouble(),
                min: 0,
                max:state.currentPageCount.toDouble() -1,
                divisions: state.currentPageCount - 1,
                onChanged: (v) => state.pageCtrl.jumpToPage(v.toInt()),
                activeColor: Colors.white,
                inactiveColor: Colors.white24,
            ),
          ),
          Container(
          height: 56,
          color: Colors.black54,
          child: Row(
            children: [
              SizedBox(width: 30),
              IconButton(
                icon: const Icon(Icons.list, color: Colors.white,size: 28,),
                onPressed: () => _showChapterDrawer(context),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.settings, color: Colors.white),
                onPressed: () => _showSettingsDrawer(context),
              ),
              SizedBox(width: 30),
            ],
          ),
        ),]
        )
        :const SizedBox.shrink(),
      ),
    );
  }
  void _showChapterDrawer(BuildContext context) {
    final state = context.read<ReaderState>();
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
              itemCount: state.comic.chapters.length,
              itemBuilder: (_, i) => ListTile(
                title: Text(state.comic.chapters[i].title),
                trailing: Text('${state.comic.chapters[i].pageCount} 页'),
                onTap: () {
                  ReaderController.jumpToChapter(context,i);
                  Navigator.pop(context);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
    void _showSettingsDrawer(BuildContext context) {
    final state = context.read<ReaderState>();
    showModalBottomSheet(
      context: context,
      builder: (_) => ChangeNotifierProvider.value(
        value: state,
        child:Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              '阅读设置',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const BrightnessSettingTile(),
          const AxisSettingTile(),
        ],
      ),
    ));
  }
}