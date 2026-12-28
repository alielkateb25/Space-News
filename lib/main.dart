import 'package:flutter/material.dart';
import 'package:space_news/screens/bookmarks_screen.dart';
import 'package:space_news/screens/blogs_screen.dart';
import 'package:space_news/screens/news_feed_screen.dart';
import 'package:space_news/screens/splash_screen.dart';
import 'package:space_news/theme/space_theme.dart';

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
      theme: SpaceTheme.darkTheme.copyWith(
        scaffoldBackgroundColor: Colors.transparent,
      ),
      // Splash screen is the entry point; it auto-navigates to MainScreen.
      home: const SplashScreen(),
    );
  }
}

/// Main screen with bottom navigation: Feed, Blogs (bonus), Bookmarks.
///
/// Uses the universe wallpaper as the app background.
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
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/wallpaper/universe-iphone-wallpaper.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: IndexedStack(
          index: _selectedIndex,
          children: _pages,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.article_outlined),
            selectedIcon: Icon(Icons.article),
            label: 'Feed',
          ),
          NavigationDestination(
            icon: Icon(Icons.rss_feed_outlined),
            selectedIcon: Icon(Icons.rss_feed),
            label: 'Blogs',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Bookmarks',
          ),
        ],
      ),
    );
  }
}
