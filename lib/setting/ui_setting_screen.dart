import 'package:flutter/material.dart';
import 'setting_axis.dart';
import 'package:provider/provider.dart';
import '../providers/provider_reader_config.dart';

void showSettingsOverlay(BuildContext context) {
  // 先拿到阅读器页已经注入的 ReaderConfig
  final config = context.read<ReaderConfig>();

  Navigator.of(context).push(
    PageRouteBuilder(
      opaque: true,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;
        final tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        return SlideTransition(position: animation.drive(tween), child: child);
      },
      pageBuilder: (_, __, ___) => 
          ChangeNotifierProvider<ReaderConfig>.value(
            value: config, // ← 把已存在的实例带进去
            child: const SettingsOverlay(),
          ),
    ),
  );
}

class SettingsOverlay extends StatelessWidget {
  const SettingsOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: Colors.black54, // 半透明背景
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context), // 左上角返回
        ),
        title: const Text('设置'),
        // backgroundColor: Colors.transparent,
        // elevation: 0,
      ),
      body: ListView(
        children: [
          _SectionTitle(text: '阅读设置'),
          const AxisSettingTile(),
        ],
      ),
    );
}
}

/* -------------------- 分类标题 -------------------- */
class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle({required this.text});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}