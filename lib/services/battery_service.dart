import 'dart:async';
import 'package:battery_plus/battery_plus.dart';

class BatteryInfo {
  final int level;
  final BatteryState state;
  BatteryInfo(this.level, this.state);
}

/// 全局单例，供 UI 层 StreamBuilder
class BatteryService {
  static final BatteryService _ins = BatteryService._();
  factory BatteryService() => _ins;
  BatteryService._();

  final _battery = Battery();
  final StreamController<BatteryInfo> _controller =
      StreamController.broadcast();

  Stream<BatteryInfo> get stream => _controller.stream;

  void start() {
    _read(); // 立即读一次
    Timer.periodic(const Duration(minutes: 1), (_) => _read());
    _battery.onBatteryStateChanged.listen((_) => _read());
  }

  Future<void> _read() async {
    final level = await _battery.batteryLevel;
    final state = await _battery.batteryState;
    _controller.add(BatteryInfo(level, state));
  }

  void dispose() => _controller.close();
}