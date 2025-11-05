import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/provider_comic_scanning.dart';
import 'ui/ui_library_screen.dart';
import 'ui/ui_leftdrawer.dart';
import 'package:flutter/services.dart';
import 'package:manga/providers/provider_reader_config.dart';
import 'package:manga/services/comic_database_service.dart';  

void main() async{
      WidgetsFlutterBinding.ensureInitialized();
      final dbService = ComicDatabaseService();
      await dbService.init();
      final readerConfig = await ReaderConfig.load();
      runApp( 
        MultiProvider(
          providers: [
              ChangeNotifierProvider(create: (_) => ComicProvider(dbService)),
              ChangeNotifierProvider(create: (_) => readerConfig), 
              ],
          child:MyApp(),
    ));
  }

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
      return MaterialApp(
        title: '本地漫画',
        home: MainScreen(),
        debugShowCheckedModeBanner: false,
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
    systemNavigationBarColor: Colors.transparent, // 设置导航栏颜色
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
