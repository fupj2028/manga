import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/provider_reader_state.dart';
import '../services/battery_service.dart';

class ReaderTopBar extends StatelessWidget {
  const ReaderTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ReaderState>();

    return Align(
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: state.showUI 
        ?Container(
          key: const ValueKey('topbar'),
          height: 56,
          color: Colors.black54,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 左侧：章节标题
              Expanded(
                child:Text(
                  state.comic.chapters[state.chapter].title,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                )
              ),
              // 右侧：电量和时间
              StreamBuilder(
                stream: BatteryService().stream, 
                builder: (_, soap){
                  if(!soap.hasData){
                    return SizedBox.shrink();
                  }
                  final info = soap.data!;
                  return Row(
                    children: [
                      Text(
                        _formatTime(),
                        style: const TextStyle(color: Colors.white,fontSize: 16),
                        ),
                      const SizedBox(width: 16),
                      Icon(
                        info.state == BatteryState.charging
                         ? Icons.battery_charging_full 
                         : Icons.battery_full,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 4),
                      Text('${info.level}%', style: const TextStyle(color: Colors.white)),
                    ],
                  );
                })
            ],
          ),
        ) 
        : SizedBox.shrink(),));
  }
    String _formatTime() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }
}