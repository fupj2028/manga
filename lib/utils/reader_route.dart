import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 自定义路由：进入/退出时平滑控制状态栏
class ReaderRoute<T> extends MaterialPageRoute<T> {
  ReaderRoute({required super.builder});

  @override
  Duration get transitionDuration => const Duration(milliseconds: 300); // 可调整

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation, Widget child) {
    // 进入时：渐进隐藏状态栏（与动画同步）
    animation.addStatusListener((status) {
      if (status == AnimationStatus.forward) {
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      }
      // 退出时：等动画 **完全结束** 再恢复状态栏
      if (status == AnimationStatus.completed) {
        // SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      }
    });
    return FadeTransition(opacity: animation, child: child);
  }
}