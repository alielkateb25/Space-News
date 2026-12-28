import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/article.dart';
import '../services/bookmark_service.dart';
import '../theme/space_theme.dart';
import '../widgets/space_image.dart';

/// Article detail: summary and a "Read full article" button.
class ArticleDetailScreen extends StatefulWidget {
  final Article article;

  const ArticleDetailScreen({super.key, required this.article});

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  final BookmarkService _bookmarks = BookmarkService.instance;
  bool _isBookmarked = false;

  @override
  void initState() {
    super.initState();
    _checkBookmark();
    // Listen for bookmark changes so the bookmark icon updates instantly
    // when toggled from the feed, blogs, or bookmarks page.
    _bookmarks.addListener(_onBookmarkChanged);
  }

  @override
  void dispose() {
    _bookmarks.removeListener(_onBookmarkChanged);
    super.dispose();
  }

  void _onBookmarkChanged() {
    _checkBookmark();
  }

  Future<void> _checkBookmark() async {
    final isMarked = await _bookmarks.isBookmarked(widget.article.id);
    if (mounted) {
      setState(() => _isBookmarked = isMarked);
    }
  }

  Future<void> _toggleBookmark() async {
    await _bookmarks.toggleBookmark(widget.article);
    if (mounted) {
      setState(() => _isBookmarked = !_isBookmarked);
    }
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not open article URL'),
              backgroundColor: Color(0xFFF87171),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: const Color(0xFFF87171),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;
    final horizontalPadding = isTablet ? 32.0 : 20.0;

    return Scaffold(
      backgroundColor: SpaceTheme.spaceDark,
      appBar: AppBar(
        backgroundColor: SpaceTheme.spaceDark,
        foregroundColor: SpaceTheme.textPrimary,
        elevation: 0,
        title: Text(
          widget.article.title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/wallpaper/universe-iphone-wallpaper.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: Column(
          children: [
          // Header image
          if (widget.article.imageUrl != null &&
              widget.article.imageUrl!.isNotEmpty)
            SpaceImage(
              url: widget.article.imageUrl,
              height: 280,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(24),
              ),
            )
          else
            Container(
              height: 280,
              color: SpaceTheme.spaceDark,
              child: const Center(
                child: Icon(
                  Icons.article_outlined,
                  color: SpaceTheme.textMuted,
                  size: 64,
                ),
              ),
            ),
          // Content
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: SpaceTheme.spaceDark,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
              child: ListView(
                padding: EdgeInsets.all(horizontalPadding),
                children: [
                  // Bookmark toggle — placed prominently near the top
                  Align(
                    alignment: Alignment.centerRight,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _isBookmarked
                            ? SpaceTheme.starGold.withValues(alpha: 0.2)
                            : SpaceTheme.spaceCard,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: Icon(
                          _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                          color: _isBookmarked
                              ? SpaceTheme.starGold
                              : SpaceTheme.textSecondary,
                        ),
                        onPressed: _toggleBookmark,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: SpaceTheme.neonBlue,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              widget.article.newsSite,
                              style: const TextStyle(
                                color: SpaceTheme.neonBlue,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: SpaceTheme.textMuted.withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        widget.article.formattedDate,
                        style: const TextStyle(
                          color: SpaceTheme.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    widget.article.summary.isNotEmpty
                        ? widget.article.summary
                        : 'No summary available.',
                    style: const TextStyle(
                      color: Color(0xFFE2E8F0),
                      fontSize: 16,
                      height: 1.7,
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: () => _openUrl(widget.article.url),
                      icon: const Icon(
                        Icons.open_in_new,
                        size: 20,
                        color: SpaceTheme.spaceDark,
                      ),
                      label: const Text(
                        'Read full article',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: SpaceTheme.spaceDark,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SpaceTheme.neonBlue,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (widget.article.authors.isNotEmpty)
                    Row(
                      children: [
                        const Icon(
                          Icons.person_outline,
                          size: 16,
                          color: SpaceTheme.textMuted,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'By ${widget.article.authors.join(', ')}',
                          style: const TextStyle(
                            color: SpaceTheme.textMuted,
                            fontSize: 13,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
  }
}
