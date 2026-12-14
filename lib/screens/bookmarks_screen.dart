import 'package:flutter/material.dart';

import '../services/bookmarks_store.dart';
import '../widgets/article_card.dart';

/// Saved reading list. Swipe a card away to remove it (with undo).
class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bookmarks = BookmarksScope.of(context);
    final items = bookmarks.items;

    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bookmark_border,
                  size: 56,
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
              const SizedBox(height: 12),
              const Text(
                'No bookmarks yet.\nTap the bookmark icon on any article to save it.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final article = items[index];
        return Dismissible(
          key: ValueKey(article.key),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 32),
            child: const Icon(Icons.delete_outline),
          ),
          onDismissed: (_) {
            bookmarks.toggle(article);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(
                content: const Text('Bookmark removed'),
                action: SnackBarAction(
                  label: 'Undo',
                  onPressed: () => bookmarks.toggle(article),
                ),
              ));
          },
          child: ArticleCard(article: article),
        );
      },
    );
  }
}
