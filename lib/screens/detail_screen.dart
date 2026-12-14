import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/article.dart';
import '../services/bookmarks_store.dart';
import '../utils/date_format.dart';
import '../widgets/article_image.dart';

/// Article detail: image, title, source, date, summary and a button that
/// opens the full article in the browser.
class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.article});

  final Article article;

  Future<void> _openInBrowser(BuildContext context) async {
    final uri = Uri.tryParse(article.url);
    final opened = uri != null &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the article')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bookmarks = BookmarksScope.of(context);
    final saved = bookmarks.isSaved(article);

    return Scaffold(
      appBar: AppBar(
        title: Text(article.newsSite),
        actions: [
          IconButton(
            tooltip: saved ? 'Remove bookmark' : 'Bookmark',
            icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
            onPressed: () => bookmarks.toggle(article),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          ArticleImage(url: article.imageUrl, height: 240),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  article.title,
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.public, size: 16,
                        color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(width: 6),
                    Text(article.newsSite,
                        style: theme.textTheme.labelLarge),
                    const SizedBox(width: 16),
                    Icon(Icons.calendar_today, size: 14,
                        color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(width: 6),
                    Text(formatDate(article.publishedAt),
                        style: theme.textTheme.labelLarge),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  article.summary.isEmpty
                      ? 'No summary available.'
                      : article.summary,
                  style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _openInBrowser(context),
                    icon: const Icon(Icons.open_in_new),
                    label: const Text('Read full article'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
