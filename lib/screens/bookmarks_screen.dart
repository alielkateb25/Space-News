import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/article.dart';
import '../services/bookmark_service.dart';
import '../theme/space_theme.dart';
import '../widgets/space_image.dart';
import 'article_detail_screen.dart';

/// A unified bookmark entry — either an Article or a Blog map.
class _BookmarkEntry {
  final String type; // 'article' or 'blog'
  final Article? article;
  final Map<String, dynamic>? blog;

  _BookmarkEntry.article(this.article)
      : type = 'article',
        blog = null;

  _BookmarkEntry.blog(this.blog)
      : type = 'blog',
        article = null;

  int get id {
    if (type == 'article') return article!.id;
    return (blog!['id'] as int?) ?? 0;
  }
}

/// Bookmarks screen: locally saved reading list of articles and blogs.
class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  final BookmarkService _bookmarks = BookmarkService.instance;

  final List<_BookmarkEntry> _entries = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
    // Listen for bookmark changes from any screen so this page updates
    // instantly — no manual refresh needed.
    _bookmarks.addListener(_onBookmarkChanged);
  }

  @override
  void dispose() {
    _bookmarks.removeListener(_onBookmarkChanged);
    super.dispose();
  }

  void _onBookmarkChanged() {
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    setState(() => _isLoading = true);
    try {
      final articles = await _bookmarks.getBookmarks();
      final blogs = await _bookmarks.getBlogBookmarks();
      if (mounted) {
        setState(() {
          _entries
            ..clear()
            ..addAll(articles.map((a) => _BookmarkEntry.article(a)))
            ..addAll(blogs.map((b) => _BookmarkEntry.blog(b)));
          // Sort by id descending (newest first)
          _entries.sort((a, b) => b.id.compareTo(a.id));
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

  Future<void> _removeEntry(_BookmarkEntry entry) async {
    if (entry.type == 'article') {
      await _bookmarks.removeBookmark(entry.id);
    } else {
      await _bookmarks.removeBlogBookmark(entry.id);
    }
    setState(() => _entries.removeWhere((e) => e.id == entry.id));
  }

  Future<void> _openDetail(_BookmarkEntry entry) async {
    if (entry.type == 'article' && entry.article != null) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ArticleDetailScreen(article: entry.article!),
        ),
      );
    } else if (entry.type == 'blog' && entry.blog != null) {
      final url = entry.blog!['url'];
      if (url != null) {
        final uri = Uri.parse(url.toString());
        try {
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          }
        } catch (_) {
          // Silently fail.
        }
      }
    }
    _loadBookmarks();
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
              : _entries.isEmpty
                  ? _buildEmptyState()
                  : RefreshIndicator(
                      color: SpaceTheme.neonBlue,
                      backgroundColor: SpaceTheme.spaceSurface,
                      onRefresh: _loadBookmarks,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _entries.length,
                        itemBuilder: (context, index) {
                          final entry = _entries[index];
                          return _BookmarkEntryTile(
                            entry: entry,
                            onTap: () => _openDetail(entry),
                            onRemove: () => _removeEntry(entry),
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
            'Tap the bookmark icon on any article or blog to save it here.',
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
}

class _BookmarkEntryTile extends StatelessWidget {
  final _BookmarkEntry entry;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _BookmarkEntryTile({
    required this.entry,
    required this.onTap,
    required this.onRemove,
  });

  String _formatDate(dynamic value) {
    if (value == null) return '';
    try {
      final date = DateTime.tryParse(value.toString());
      if (date == null) return value.toString();
      final month = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ][date.month - 1];
      return '${date.day} $month ${date.year}';
    } catch (_) {
      return value.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArticle = entry.type == 'article';
    final article = entry.article;
    final blog = entry.blog;

    final title = isArticle
        ? (article?.title ?? 'Untitled')
        : (blog?['title'] ?? 'Untitled');
    final site = isArticle
        ? (article?.newsSite ?? '')
        : (blog?['site_name'] ?? blog?['news_site'] ?? '');
    final date = isArticle
        ? article?.formattedDate
        : _formatDate(blog?['published_at']);
    final imageUrl = isArticle
        ? article?.imageUrl
        : (blog?['image_url'] as String?);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (imageUrl != null && imageUrl.isNotEmpty)
                SpaceImage(
                  url: imageUrl,
                  height: 160,
                  borderRadius: BorderRadius.zero,
                )
              else
                Container(
                  height: 160,
                  color: SpaceTheme.spaceCard,
                  child: Center(
                    child: Icon(
                      isArticle ? Icons.article_outlined : Icons.rss_feed_outlined,
                      color: SpaceTheme.textMuted,
                      size: 48,
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: isArticle
                                      ? SpaceTheme.neonBlue
                                      : SpaceTheme.nebulaPurple,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                site,
                                style: TextStyle(
                                  color: isArticle
                                      ? SpaceTheme.neonBlue
                                      : SpaceTheme.nebulaPurple,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: SpaceTheme.textMuted.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          date ?? '',
                          style: const TextStyle(
                            color: SpaceTheme.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              color: SpaceTheme.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              height: 1.3,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 10),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: SpaceTheme.cometRed,
                            size: 20,
                          ),
                          onPressed: onRemove,
                          tooltip: 'Remove bookmark',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
