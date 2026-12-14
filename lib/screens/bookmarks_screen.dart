import 'package:flutter/material.dart';

import '../models/article.dart';
import '../services/api_service.dart';
import '../services/bookmark_service.dart';
import 'article_detail_screen.dart';

/// Bookmarks screen: locally saved reading list.
class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  final ApiService _api = ApiService();
  final BookmarkService _bookmarks = BookmarkService();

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
      appBar: AppBar(
        title: const Text('Bookmarks'),
        centerTitle: true,
        backgroundColor: const Color(0xFF0B1026),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.blueAccent))
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline,
                          color: Colors.redAccent, size: 48),
                      const SizedBox(height: 16),
                      Text(
                        'Failed to load bookmarks',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 16),
                      ),
                    ],
                  ),
                )
              : _bookmarked.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.bookmark_border,
                              color: Colors.grey, size: 64),
                          const SizedBox(height: 16),
                          Text(
                            'No bookmarks yet',
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 18,
                                fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tap the bookmark icon on any article to save it here.',
                            style: TextStyle(
                                color: Colors.grey.withValues(alpha: 0.6),
                                fontSize: 14),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      color: Colors.blueAccent,
                      onRefresh: _loadBookmarks,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: _bookmarked.length,
                        itemBuilder: (context, index) {
                          final article = _bookmarked[index];
                          return _BookmarkItem(
                            article: article,
                            onTap: () => _openDetail(article),
                            onRemove: () => _removeBookmark(article),
                          );
                        },
                      ),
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

class _BookmarkItem extends StatelessWidget {
  final Article article;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _BookmarkItem({
    required this.article,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      color: const Color(0xFF121933),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: article.imageUrl != null && article.imageUrl!.isNotEmpty
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  article.imageUrl!,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 60,
                    height: 60,
                    color: const Color(0xFF1C254A),
                    child: const Icon(Icons.image_not_supported,
                        color: Colors.grey, size: 20),
                  ),
                ),
              )
            : Container(
                width: 60,
                height: 60,
                color: const Color(0xFF1C254A),
                child: const Icon(Icons.article, color: Colors.grey, size: 24),
              ),
        title: Text(
          article.title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            children: [
              Text(
                article.newsSite,
                style: TextStyle(
                  color: Colors.blueAccent.withValues(alpha: 0.9),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                article.formattedDate,
                style: TextStyle(
                  color: Colors.grey.withValues(alpha: 0.6),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: onRemove,
              tooltip: 'Remove bookmark',
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
