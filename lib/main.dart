import 'package:flutter/material.dart';
import 'package:space_news/screens/bookmarks_screen.dart';
import 'package:space_news/screens/blogs_screen.dart';
import 'package:space_news/screens/news_feed_screen.dart';
import 'package:space_news/screens/splash_screen.dart';

void main() {
  runApp(const SpaceNewsApp());
}

class SpaceNewsApp extends StatelessWidget {
  const SpaceNewsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SpaceNews',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF0B1026),
          secondary: Color(0xFF1C254A),
          surface: Color(0xFF121933),
        ),
        scaffoldBackgroundColor: const Color(0xFF0B1026),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0B1026),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        cardTheme: const CardThemeData(
          color: Color(0xFF121933),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blueAccent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
      // Splash screen is the entry point; it auto-navigates to MainScreen.
      home: const SplashScreen(),
      routes: {
        '/main': (_) => const MainScreen(),
      },
    );
  }
}

/// Main screen with bottom navigation: Feed, Blogs (bonus), Bookmarks.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const NewsFeedScreen(),
    const BlogsScreen(),
    const BookmarksScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        backgroundColor: const Color(0xFF0B1026),
        indicatorColor: Colors.blueAccent.withValues(alpha: 0.15),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.article_outlined),
            selectedIcon: Icon(Icons.article, color: Colors.blueAccent),
            label: 'Feed',
          ),
          NavigationDestination(
            icon: Icon(Icons.rss_feed_outlined),
            selectedIcon: Icon(Icons.rss_feed, color: Colors.blueAccent),
            label: 'Blogs',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark, color: Colors.amber),
            label: 'Bookmarks',
          ),
        ],
      ),
    );
  }
}
