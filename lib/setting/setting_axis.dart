import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/provider_reader_config.dart';

class AxisSettingTile extends StatelessWidget {
  const AxisSettingTile({super.key});

  @override
  Widget build(BuildContext context) {
    final config = context.read<ReaderConfig>();
    return ListTile(
      leading: const Icon(Icons.swap_horiz),
      title: const Text('阅读方向'),
      trailing: ToggleButtons(
        isSelected: context.watch<ReaderConfig>().axisToggleStatus,
        onPressed: (i) => config.axis = i == 0 ? Axis.horizontal : Axis.vertical,
        children: const [
          Icon(Icons.horizontal_distribute),
          Icon(Icons.vertical_distribute),
        ],
      ),
    );
  }
}