import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/article.dart';

/// Persists bookmarked articles locally using SharedPreferences.
///
/// Stores the full article JSON so bookmarks work offline and can be
/// restored without re-fetching from the API.
///
/// Uses a singleton so all screens share the same cached preferences
/// instance and bookmark state stays consistent across the app.
class BookmarkService {
  BookmarkService._internal();
  static final BookmarkService instance = BookmarkService._internal();

  static const String _key = 'space_news_bookmarks';

  SharedPreferences? _prefs;

  Future<void> _init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  Future<SharedPreferences> get _p async {
    await _init();
    return _prefs!;
  }

  /// Returns all bookmarked articles, reconstructed from stored JSON.
  Future<List<Article>> getBookmarks() async {
    final prefs = await _p;
    final jsonList = prefs.getStringList(_key) ?? <String>[];
    return jsonList
        .map((s) {
          try {
            return Article.fromJson(jsonDecode(s) as Map<String, dynamic>);
          } catch (_) {
            return null;
          }
        })
        .whereType<Article>()
        .toList();
  }

  /// Returns the set of bookmarked article IDs.
  Future<Set<int>> getBookmarkIds() async {
    final articles = await getBookmarks();
    return articles.map((a) => a.id).toSet();
  }

  /// Returns true if [articleId] is bookmarked.
  Future<bool> isBookmarked(int articleId) async {
    return (await getBookmarkIds()).contains(articleId);
  }

  /// Toggles the bookmark state for [article].
  Future<void> toggleBookmark(Article article) async {
    final isMarked = await isBookmarked(article.id);
    if (isMarked) {
      await removeBookmark(article.id);
    } else {
      await _addBookmark(article);
    }
  }

  Future<void> _addBookmark(Article article) async {
    final prefs = await _p;
    final jsonList = prefs.getStringList(_key) ?? <String>[];

    // Avoid duplicates
    if (jsonList.any((s) {
      try {
        return Article.fromJson(jsonDecode(s) as Map<String, dynamic>).id ==
            article.id;
      } catch (_) {
        return false;
      }
    })) {
      return;
    }

    jsonList.add(jsonEncode(article.toJson()));
    await prefs.setStringList(_key, jsonList);
  }

  /// Removes [articleId] from bookmarks.
  Future<void> removeBookmark(int articleId) async {
    final prefs = await _p;
    final jsonList = prefs.getStringList(_key) ?? <String>[];
    jsonList.removeWhere((s) {
      try {
        return Article.fromJson(jsonDecode(s) as Map<String, dynamic>).id ==
            articleId;
      } catch (_) {
        return false;
      }
    });
    await prefs.setStringList(_key, jsonList);
  }

  /// Clears all bookmarks.
  Future<void> clearAll() async {
    final prefs = await _p;
    await prefs.remove(_key);
  }
}
