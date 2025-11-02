import 'package:flutter/material.dart';
import 'package:manga/models/reader_config.dart';
import 'package:provider/provider.dart';
import 'providers/comic_provider.dart';
import 'screens/library_screen.dart';
import 'widget/drawer.dart';
import 'package:flutter/services.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ComicProvider()),
        ChangeNotifierProvider(create: (_) => ReaderConfig()),
      ],
      child: MaterialApp(
        title: '本地漫画',
        home: MainScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  MainScreenState createState() => MainScreenState();
}

class MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0; // 当前页索引

  final List<Widget> _pages = [
    const LibraryScreen(), // 首页
    // const SettingsScreen(),  // 设置
    // const AboutScreen(),     // 关于
  ];

  void _onDestinationSelected(int index) {
    setState(() => _selectedIndex = index);
    Navigator.pop(context); // 关闭抽屉
  }
  @override
  void initState() {
    super.initState();
        SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
    systemNavigationBarColor: Colors.white, // 设置导航栏颜色
  ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        leading: Builder(
          // ← 包一层 Builder
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () =>
                Scaffold.of(context).openDrawer(), // 现在能找到 Scaffold
          ),
        ),
        title: const Text('我的漫画'),
        actions: [
    IconButton(
      icon: const Icon(Icons.refresh),
      onPressed: () => context.read<ComicProvider>().scan(), // 直接调用 Provider
    ),
  ],
      ),
      // extendBodyBehindAppBar:true,
      drawer: AppDrawer(onDestinationSelected: _onDestinationSelected),
      body: _pages[_selectedIndex], // 只切换 body，不重建抽屉
    );
  }
}
