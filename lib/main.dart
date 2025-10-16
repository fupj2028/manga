import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/comic_provider.dart';
import 'screens/library_screen.dart';
void main() => runApp(MyApp());
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ComicProvider(),
      child: MaterialApp(
        title: '本地漫画',
        home: LibraryScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}