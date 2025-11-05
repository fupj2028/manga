import 'package:flutter/material.dart';
import 'package:screen_brightness/screen_brightness.dart';

class BrightnessSettingTile extends StatefulWidget {
  const BrightnessSettingTile({super.key});

  @override
  State<BrightnessSettingTile> createState() => _BrightnessSettingTileState();
}

class _BrightnessSettingTileState extends State<BrightnessSettingTile> {
  double _value = 0.5; // 0.0 ~ 1.0

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      _value = await ScreenBrightness().application; // 获取系统亮度
    } catch (_) {
      _value = 0.5; // 失败给个默认值
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.brightness_6),
      title: const Text('亮度'),
      trailing: SizedBox(
        width: 200,
        child: Slider(
          value: _value,
          onChanged: (v) async {
            setState(() => _value = v);
            try {
              await ScreenBrightness().setApplicationScreenBrightness(v);
            } catch (_) {
              // 可忽略，或 toast 提示
            }
          },
        ),
      ),
    );
  }
}