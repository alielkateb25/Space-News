import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/article.dart';
import 'screens/bookmarks_screen.dart';
import 'screens/feed_screen.dart';
import 'services/api_service.dart';
import 'services/bookmarks_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(SpaceNewsApp(bookmarks: BookmarksStore(prefs), api: ApiService()));
}

class SpaceNewsApp extends StatelessWidget {
  const SpaceNewsApp({super.key, required this.bookmarks, required this.api});

  final BookmarksStore bookmarks;
  final ApiService api;

  @override
  Widget build(BuildContext context) {
    return BookmarksScope(
      store: bookmarks,
      child: MaterialApp(
        title: 'SpaceNews',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF3D5AFE),
            brightness: Brightness.dark,
          ),
          scaffoldBackgroundColor: const Color(0xFF0B0E1A),
        ),
        home: HomeScreen(api: api),
      ),
    );
  }
}

/// Bottom navigation: News · Blogs · Bookmarks. An [IndexedStack] keeps each
/// tab's scroll position and loaded pages when switching.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.api});

  final ApiService api;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  static const _titles = ['SpaceNews', 'Space Blogs', 'Reading list'];

  @override
  Widget build(BuildContext context) {
    final saved = BookmarksScope.of(context).items.length;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.rocket_launch),
            const SizedBox(width: 10),
            Text(_titles[_tab],
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: IndexedStack(
          index: _tab,
          children: [
            FeedScreen(kind: ArticleKind.article, api: widget.api),
            FeedScreen(kind: ArticleKind.blog, api: widget.api),
            const BookmarksScreen(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.newspaper_outlined),
            selectedIcon: Icon(Icons.newspaper),
            label: 'News',
          ),
          const NavigationDestination(
            icon: Icon(Icons.article_outlined),
            selectedIcon: Icon(Icons.article),
            label: 'Blogs',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: saved > 0,
              label: Text('$saved'),
              child: const Icon(Icons.bookmark_border),
            ),
            selectedIcon: const Icon(Icons.bookmark),
            label: 'Bookmarks',
          ),
        ],
      ),
    );
  }
}
