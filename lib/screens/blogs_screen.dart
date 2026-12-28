import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/api_service.dart';
import '../services/bookmark_service.dart';
import '../theme/space_theme.dart';
import '../widgets/space_image.dart';

/// Blogs tab (bonus): lists blogs from /v4/blogs.
class BlogsScreen extends StatefulWidget {
  const BlogsScreen({super.key});

  @override
  State<BlogsScreen> createState() => _BlogsScreenState();
}

class _BlogsScreenState extends State<BlogsScreen> {
  final ApiService _api = ApiService();
  final BookmarkService _bookmarks = BookmarkService.instance;

  final List<Map<String, dynamic>> _blogs = [];
  Set<int> _blogBookmarkIds = {};
  bool _isLoading = true;
  int _offset = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadBlogs();
    _loadBlogBookmarks();
    // Listen for bookmark changes so blog bookmark icons update instantly
    // when toggled from the bookmarks page or detail screen.
    _bookmarks.addListener(_onBookmarkChanged);
  }

  @override
  void dispose() {
    _api.dispose();
    _bookmarks.removeListener(_onBookmarkChanged);
    super.dispose();
  }

  void _onBookmarkChanged() {
    _loadBlogBookmarks();
  }

  Future<void> _loadBlogs({bool reset = false}) async {
    if (reset) {
      _offset = 0;
      _blogs.clear();
    }
    setState(() => _isLoading = true);

    try {
      final fetched = await _api.fetchBlogs(
        limit: 20,
        offset: _offset,
      );
      if (mounted) {
        setState(() {
          _blogs.addAll(fetched);
          _offset += fetched.length;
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

  Future<void> _loadBlogBookmarks() async {
    final ids = await _bookmarks.getBlogBookmarkIds();
    if (mounted) {
      setState(() => _blogBookmarkIds = ids);
    }
  }

  bool _isBlogBookmarked(int id) => _blogBookmarkIds.contains(id);

  Future<void> _toggleBlogBookmark(Map<String, dynamic> blog) async {
    await _bookmarks.toggleBlogBookmark(blog);
    final ids = await _bookmarks.getBlogBookmarkIds();
    if (mounted) {
      setState(() => _blogBookmarkIds = ids);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: SpaceTheme.spaceDark,
        foregroundColor: SpaceTheme.textPrimary,
        elevation: 0,
        title: const Text(
          'Blogs',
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
              : _blogs.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _blogs.length,
                      itemBuilder: (context, index) {
                        final blog = _blogs[index];
                        return _BlogItem(
                          blog: blog,
                          isBookmarked:
                              _isBlogBookmarked((blog['id'] as int?) ?? 0),
                          onToggleBookmark: () => _toggleBlogBookmark(blog),
                        );
                      },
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
            'Failed to load blogs',
            style: TextStyle(
              color: SpaceTheme.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => _loadBlogs(reset: true),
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
              Icons.rss_feed,
              color: SpaceTheme.textMuted,
              size: 40,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'No blogs found',
            style: const TextStyle(
              color: SpaceTheme.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _BlogItem extends StatelessWidget {
  final Map<String, dynamic> blog;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;

  const _BlogItem({
    required this.blog,
    required this.isBookmarked,
    required this.onToggleBookmark,
  });

  Future<void> _openUrl(String? url) async {
    if (url == null || url.isEmpty) return;
    final uri = Uri.parse(url);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      // Silently fail — URL may not be launchable.
    }
  }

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
    final title = blog['title'] ?? 'Untitled';
    final site = blog['site_name'] ?? blog['news_site'] ?? '';
    final date = _formatDate(blog['published_at']);
    final imageUrl = blog['image_url'];
    final url = blog['url'];

    return GestureDetector(
      onTap: () => _openUrl(url),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (imageUrl != null && imageUrl.toString().isNotEmpty)
                SpaceImage(
                  url: imageUrl.toString(),
                  height: 160,
                  borderRadius: BorderRadius.zero,
                )
              else
                Container(
                  height: 160,
                  color: SpaceTheme.spaceCard,
                  child: const Center(
                    child: Icon(
                      Icons.rss_feed_outlined,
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
                                  color: SpaceTheme.nebulaPurple,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                site,
                                style: const TextStyle(
                                  color: SpaceTheme.nebulaPurple,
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
                          date,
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
                        GestureDetector(
                          onTap: onToggleBookmark,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: isBookmarked
                                  ? SpaceTheme.starGold.withValues(alpha: 0.2)
                                  : SpaceTheme.spaceElevated,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isBookmarked
                                  ? Icons.bookmark
                                  : Icons.bookmark_border,
                              color: isBookmarked
                                  ? SpaceTheme.starGold
                                  : SpaceTheme.textMuted,
                              size: 20,
                            ),
                          ),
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
