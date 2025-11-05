import 'dart:io';
import 'package:flutter/material.dart';
import 'package:manga/providers/provider_reader_config.dart';
import 'package:provider/provider.dart';
import '../providers/provider_reader_state.dart';

class ReaderImageView extends StatefulWidget {
  const ReaderImageView({super.key});

  @override
  State<ReaderImageView> createState() => _ReaderImageViewState();
}

class _ReaderImageViewState extends State<ReaderImageView> {
  // final PageController _pageCtrl = PageController();
  double _scale = 1.0;
  double _prevScale = 1.0;
  bool _isZoomed = false;

  @override
  void dispose() {
    // _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ReaderState>();

    final pages = state.currentPages;
    return GestureDetector(
      onTap: () => context.read<ReaderState>().showUI =
          !context.read<ReaderState>().showUI,
      child: context.watch<ReaderConfig>().axis == Axis.horizontal
          ? PageView.builder(
              controller: state.pageCtrl,
              itemCount: pages.length,
              onPageChanged: (i) => state.page = i,
              itemBuilder: (_, i) => _buildImage(pages[i]),
            )
          : ListView.builder(
              controller: state.pageCtrl,
              itemCount: pages.length,
              cacheExtent: 5 * MediaQuery.of(context).size.width,
              itemBuilder: (_, i) => _buildImage(pages[i]),
            ),
    );
  }


  Widget _buildImage(String path) {
    return GestureDetector(
      onDoubleTap: _handleDoubleTap,
      onScaleUpdate: _handleScaleUpdate,
      onScaleEnd: _handleScaleEnd,
      child: Transform.scale(
        scale: _scale,
        alignment: Alignment.center,
        child: Image.file(
          File(path),
          fit: BoxFit.contain,
          width: double.infinity,
          cacheWidth: MediaQuery.of(context).size.width.toInt()*2,
        ),
      ),
    );
  }

  void _handleDoubleTap() {
    setState(() {
      _scale = _isZoomed ? 1.0 : 2.0;
      _isZoomed = !_isZoomed;
    });
  }

  void _handleScaleUpdate(ScaleUpdateDetails d) {
    setState(() => _scale = (_prevScale * d.scale).clamp(1.0, 4.0));
  }

  void _handleScaleEnd(ScaleEndDetails d) {
    _prevScale = _scale;
    _isZoomed = _scale > 1.0;
  }
}