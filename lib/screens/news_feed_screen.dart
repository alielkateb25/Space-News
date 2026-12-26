import 'dart:ui';
import 'dart:async';
import 'package:flutter/material.dart';

import '../models/article.dart';
import '../services/api_service.dart';
import '../services/bookmark_service.dart';
import '../theme/space_theme.dart';
import '../widgets/article_card.dart';
import 'article_detail_screen.dart';

/// News feed screen: pull-to-refresh, title search, infinite scroll.
class NewsFeedScreen extends StatefulWidget {
  const NewsFeedScreen({super.key});

  @override
  State<NewsFeedScreen> createState() => _NewsFeedScreenState();
}

class _NewsFeedScreenState extends State<NewsFeedScreen> {
  final ApiService _api = ApiService();
  final BookmarkService _bookmarks = BookmarkService.instance;

  final List<Article> _articles = [];
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = false;
  bool _isRefreshing = false;
  bool _hasMore = true;
  int _offset = 0;
  Set<int> _bookmarkIds = {};
  String? _error;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
    _loadArticles(reset: true);
    _scrollController.addListener(_onScroll);
    // Listen for bookmark changes so the bookmark icon updates instantly
    // when toggled from the detail screen or bookmarks page.
    _bookmarks.addListener(_onBookmarkChanged);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    _api.dispose();
    _bookmarks.removeListener(_onBookmarkChanged);
    super.dispose();
  }

  void _onBookmarkChanged() {
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    final ids = await _bookmarks.getBookmarkIds();
    if (mounted) {
      setState(() => _bookmarkIds = ids);
    }
  }

  Future<void> _loadArticles({bool reset = false}) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _error = null;
      if (reset) {
        _offset = 0;
        _hasMore = true;
        _articles.clear();
      }
    });

    try {
      final fetched = await _api.fetchArticles(
        limit: 20,
        offset: reset ? 0 : _offset,
        query: _searchController.text.trim().isEmpty
            ? null
            : _searchController.text.trim(),
      );

      if (mounted) {
        setState(() {
          _articles.addAll(fetched);
          _offset += fetched.length;
          _hasMore = fetched.length == 20;
          _isLoading = false;
          _isRefreshing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
          _isRefreshing = false;
        });
      }
    }
  }

  Future<void> _onRefresh() async {
    await _loadArticles(reset: true);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoading &&
        _hasMore) {
      _loadArticles();
    }
  }

  Future<void> _toggleBookmark(Article article) async {
    await _bookmarks.toggleBookmark(article);
    final ids = await _bookmarks.getBookmarkIds();
    if (mounted) {
      setState(() => _bookmarkIds = ids);
    }
  }

  bool _isBookmarked(int id) => _bookmarkIds.contains(id);

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;
    final horizontalPadding = isTablet ? 32.0 : 16.0;
    final headerPadding = isTablet ? 64.0 : 20.0;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          // Header
          Container(
            color: SpaceTheme.spaceDark,
            padding: EdgeInsets.fromLTRB(headerPadding, 44, headerPadding, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        'assets/logos/orbite-icone-app.png',
                        fit: BoxFit.cover,
                        width: 44,
                        height: 44,
                        errorBuilder: (_, __, ___) => Container(
                          color: SpaceTheme.neonBlue.withValues(alpha: 0.2),
                          child: const Icon(
                            Icons.rocket_launch,
                            color: SpaceTheme.neonBlue,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: isTablet ? 16 : 12),
                    Text(
                      'SpaceNews',
                      style: TextStyle(
                        color: SpaceTheme.textPrimary,
                        fontSize: isTablet ? 28 : 24,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: isTablet ? 32 : 24),
              ],
            ),
          ),
          // Search bar with space background behind it
          Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  'assets/wallpaper/universe-iphone-wallpaper.jpg',
                  fit: BoxFit.cover,
                ),
              ),
              Container(
                color: SpaceTheme.spaceCard,
                padding: EdgeInsets.fromLTRB(horizontalPadding, 0, horizontalPadding, 20),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                    child: TextField(
                      controller: _searchController,
                      style: const TextStyle(color: SpaceTheme.textPrimary),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: SpaceTheme.spaceCard,
                        hintText: 'Search by title (e.g. NASA)',
                        hintStyle: TextStyle(
                          color: SpaceTheme.textMuted.withValues(alpha: 0.7),
                        ),
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  _loadArticles(reset: true);
                                },
                              )
                            : null,
                      ),
                      onChanged: (_) {
                        _searchDebounce?.cancel();
                        _searchDebounce = Timer(const Duration(milliseconds: 500), () {
                          if (mounted) _loadArticles(reset: true);
                        });
                      },
                      onSubmitted: (_) => _loadArticles(reset: true),
                    ),
                  ),
                ),
              ),
            ],
          ),
          // Feed
          Expanded(
            child: RefreshIndicator(
              color: SpaceTheme.neonBlue,
              backgroundColor: SpaceTheme.spaceSurface,
              onRefresh: _onRefresh,
              child: _isRefreshing && _articles.isEmpty
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: SpaceTheme.neonBlue,
                      ),
                    )
                  : _error != null && _articles.isEmpty
                      ? _buildErrorState()
                      : ListView.builder(
                          controller: _scrollController,
                          itemCount: _articles.length + (_hasMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == _articles.length) {
                              return Padding(
                                padding: EdgeInsets.all(horizontalPadding),
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    color: SpaceTheme.neonBlue,
                                  ),
                                ),
                              );
                            }
                            final article = _articles[index];
                            return ArticleCard(
                              article: article,
                              isBookmarked: _isBookmarked(article.id),
                              onTap: () => _openDetail(article),
                              onToggleBookmark: () =>
                                  _toggleBookmark(article),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.wifi_off,
            color: SpaceTheme.cometRed,
            size: 56,
          ),
          const SizedBox(height: 16),
          Text(
            'Unable to load news',
            style: TextStyle(
              color: SpaceTheme.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Check your connection and try again.',
            style: TextStyle(
              color: SpaceTheme.textMuted,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => _loadArticles(reset: true),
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

  Future<void> _openDetail(Article article) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ArticleDetailScreen(article: article),
      ),
    );
    _loadBookmarks();
  }
}
