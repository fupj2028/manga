import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:manga/providers/provider_comic_scanning.dart';
import 'package:manga/setting/ui_setting_screen.dart';

class AppDrawer extends StatelessWidget {
  final void Function(int) onDestinationSelected;

  const AppDrawer({required this.onDestinationSelected, super.key});

  @override
  Widget build(BuildContext context) {
    return NavigationDrawer(
      onDestinationSelected: (index) {
    switch (index) {
      case 1: // 设置在最后
 showSettingsOverlay(context);
        break;
      default:
        break;
    }
  },
      children: [
        Padding(padding: const EdgeInsets.fromLTRB(0, 0, 0, 20), child: _buildHeader(context)),
        const NavigationDrawerDestination(icon: Icon(Icons.home), label: Text('首页')),
        const NavigationDrawerDestination(icon: Icon(Icons.settings), label: Text('设置')),
        const NavigationDrawerDestination(icon: Icon(Icons.info), label: Text('关于')),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    final comic = context.watch<ComicProvider>().comics.firstOrNull;
    return Container(
  decoration: BoxDecoration(
    image: DecorationImage(
      image: FileImage(File(comic!.coverPath!)),
      fit: BoxFit.cover,
    ),
  ),
    height: 200,
  child: Align(
    alignment: Alignment.bottomLeft,
    child: Text(comic.title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
  ),

);
  }
}