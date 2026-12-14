import 'package:flutter/material.dart';

import '../models/article.dart';
import '../services/api_service.dart';
import '../services/bookmark_service.dart';
import '../theme/space_theme.dart';
import '../widgets/article_card.dart';
import 'article_detail_screen.dart';

/// Bookmarks screen: locally saved reading list.
class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  final ApiService _api = ApiService();
  final BookmarkService _bookmarks = BookmarkService.instance;

  final List<Article> _bookmarked = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  @override
  void dispose() {
    _api.dispose();
    super.dispose();
  }

  Future<void> _loadBookmarks() async {
    setState(() => _isLoading = true);
    try {
      final ids = await _bookmarks.getBookmarks();
      final articles = <Article>[];

      for (final id in ids) {
        try {
          final fetched = await _api.fetchArticles(limit: 1, offset: 0);
          final found = fetched.where((a) => a.id == id).toList();
          if (found.isNotEmpty) {
            articles.add(found.first);
          }
        } catch (_) {
          // Skip articles that can't be re-fetched.
        }
      }

      if (mounted) {
        setState(() {
          _bookmarked.clear();
          _bookmarked.addAll(articles);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _removeBookmark(Article article) async {
    await _bookmarks.removeBookmark(article.id);
    setState(() => _bookmarked.removeWhere((a) => a.id == article.id));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SpaceTheme.spaceDark,
      appBar: AppBar(
        backgroundColor: SpaceTheme.spaceDark,
        foregroundColor: SpaceTheme.textPrimary,
        elevation: 0,
        title: const Text(
          'Bookmarks',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: SpaceTheme.neonBlue,
              ),
            )
          : _error != null
              ? _buildErrorState()
              : _bookmarked.isEmpty
                  ? _buildEmptyState()
                  : RefreshIndicator(
                      color: SpaceTheme.neonBlue,
                      backgroundColor: SpaceTheme.spaceSurface,
                      onRefresh: _loadBookmarks,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _bookmarked.length,
                        itemBuilder: (context, index) {
                          final article = _bookmarked[index];
                          return ArticleCard(
                            article: article,
                            isBookmarked: true,
                            onTap: () => _openDetail(article),
                            onToggleBookmark: () =>
                                _removeBookmark(article),
                          );
                        },
                      ),
                    ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline,
            color: SpaceTheme.cometRed,
            size: 56,
          ),
          const SizedBox(height: 16),
          Text(
            'Failed to load bookmarks',
            style: TextStyle(
              color: SpaceTheme.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _loadBookmarks,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: SpaceTheme.neonBlue,
              foregroundColor: SpaceTheme.spaceDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: SpaceTheme.spaceCard,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.bookmark_border,
              color: SpaceTheme.textMuted,
              size: 40,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'No bookmarks yet',
            style: const TextStyle(
              color: SpaceTheme.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the bookmark icon on any article to save it here.',
            style: TextStyle(
              color: SpaceTheme.textMuted,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Future<void> _openDetail(Article article) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ArticleDetailScreen(article: article),
      ),
    );
    _loadBookmarks();
  }
}
