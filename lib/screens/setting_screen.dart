import 'package:flutter/material.dart';

void showSettingsOverlay(BuildContext context) {
  Navigator.of(context).push(
    PageRouteBuilder(
      opaque: true, // 半透明
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = Offset(1.0, 0.0); // 从右进入
      const end = Offset.zero;
      const curve = Curves.easeInOut;

      final tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
      final offsetAnimation = animation.drive(tween);

      return SlideTransition(position: offsetAnimation, child: child);
    },
      pageBuilder: (_, __, ___) => const SettingsOverlay(),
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
          ListTile(leading: const Icon(Icons.brightness_6), title: const Text('亮度'),   trailing: SizedBox( // ← 包一层 SizedBox，给官方「固定宽度」
    width: 120, // 官方 Material 3 标准宽度
    child: Slider(value: 0.5, onChanged: (_) {}),
  ),)
          // ListTile(leading: const Icon(Icons.swap_vert), title: const Text('阅读方向'), trailing: DropdownButton<Axis>(...)),
        ],
      ),
    );
}
}