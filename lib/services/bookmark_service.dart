import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/article.dart';

/// Persists bookmarked articles locally using SharedPreferences.
///
/// Stores the full article JSON so bookmarks work offline and can be
/// restored without re-fetching from the API. Also handles legacy data
/// stored as plain ID strings (from earlier versions).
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

  /// Returns all bookmarked articles reconstructed from stored JSON.
  /// Entries stored as legacy plain ID strings cannot be reconstructed
  /// without an API call, so they are omitted here.
  Future<List<Article>> getBookmarks() async {
    final prefs = await _p;
    final jsonList = prefs.getStringList(_key) ?? <String>[];
    return jsonList
        .map((s) {
          try {
            final decoded = jsonDecode(s);
            if (decoded is Map<String, dynamic>) {
              return Article.fromJson(decoded);
            }
          } catch (_) {
            // Legacy plain ID string or invalid entry — skip here;
            // it is still counted by getBookmarkIds().
          }
          return null;
        })
        .whereType<Article>()
        .toList();
  }

  /// Returns the set of bookmarked article IDs.
  ///
  /// Handles both legacy plain ID strings and full JSON article entries.
  Future<Set<int>> getBookmarkIds() async {
    final prefs = await _p;
    final jsonList = prefs.getStringList(_key) ?? <String>[];
    final ids = <int>{};

    for (final s in jsonList) {
      // Try parsing as full JSON article first.
      try {
        final decoded = jsonDecode(s);
        if (decoded is Map<String, dynamic>) {
          final id = decoded['id'] as int?;
          if (id != null) {
            ids.add(id);
          }
          continue;
        }
      } catch (_) {
        // Not JSON — fall through to plain ID parsing below.
      }

      // Try parsing as a legacy plain ID string.
      try {
        ids.add(int.parse(s));
      } catch (_) {
        // Skip invalid entries.
      }
    }

    return ids;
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

    // Avoid duplicates (check by ID).
    final exists = jsonList.any((s) {
      try {
        final decoded = jsonDecode(s);
        if (decoded is Map<String, dynamic>) {
          return decoded['id'] == article.id;
        }
        return int.tryParse(s) == article.id;
      } catch (_) {
        return false;
      }
    });

    if (exists) {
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
        final decoded = jsonDecode(s);
        if (decoded is Map<String, dynamic>) {
          return decoded['id'] == articleId;
        }
        return int.tryParse(s) == articleId;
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
