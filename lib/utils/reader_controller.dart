import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/provider_reader_state.dart';
import '../providers/provider_reader_config.dart';

/// 把所有“命令”封装成静态方法，UI 层直接调
class ReaderController {
  static void toggleUI(BuildContext ctx) {
    final s = ctx.read<ReaderState>();
    s.showUI = !s.showUI;
  }

  static void jumpToChapter(BuildContext ctx, int idx) {
    ctx.read<ReaderState>().jumpToChapter(idx);
  }

  static void switchAxis(BuildContext ctx, Axis axis) {
    ctx.read<ReaderConfig>().axis = axis;
  }
}