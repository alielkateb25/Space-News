import 'package:flutter/material.dart';

import '../models/article.dart';
import '../screens/detail_screen.dart';
import '../services/bookmarks_store.dart';
import '../utils/date_format.dart';
import 'article_image.dart';

/// Feed item: image, title, news site and date, with a bookmark toggle.
class ArticleCard extends StatelessWidget {
  const ArticleCard({super.key, required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bookmarks = BookmarksScope.of(context);
    final saved = bookmarks.isSaved(article);

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => DetailScreen(article: article)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ArticleImage(url: article.imageUrl, height: 180),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          article.title,
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${article.newsSite} · ${formatDate(article.publishedAt)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: saved ? 'Remove bookmark' : 'Bookmark',
                    icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
                    color: saved ? theme.colorScheme.primary : null,
                    onPressed: () => bookmarks.toggle(article),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
