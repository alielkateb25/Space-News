import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/article.dart';

/// Persists bookmarked articles and blogs locally using SharedPreferences.
///
/// Stores the full item JSON so bookmarks work offline and can be
/// restored without re-fetching from the API. Articles and blogs are
/// stored under separate keys since they have different data shapes.
///
/// Uses a singleton so all screens share the same cached preferences
/// instance and bookmark state stays consistent across the app.
///
/// Mixes in [ChangeNotifier] so any screen can listen and react
/// instantly when bookmarks are added or removed — no manual refresh needed.
class BookmarkService with ChangeNotifier {
  BookmarkService._internal();
  static final BookmarkService instance = BookmarkService._internal();

  static const String _articleKey = 'space_news_bookmarks';
  static const String _blogKey = 'space_news_blog_bookmarks';

  SharedPreferences? _prefs;

  Future<void> _init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  Future<SharedPreferences> get _p async {
    await _init();
    return _prefs!;
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // Articles
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  /// Returns all bookmarked articles reconstructed from stored JSON.
  Future<List<Article>> getBookmarks() async {
    final prefs = await _p;
    final jsonList = prefs.getStringList(_articleKey) ?? <String>[];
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
  Future<Set<int>> getBookmarkIds() async {
    final prefs = await _p;
    final jsonList = prefs.getStringList(_articleKey) ?? <String>[];
    final ids = <int>{};

    for (final s in jsonList) {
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
    final jsonList = prefs.getStringList(_articleKey) ?? <String>[];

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
    await prefs.setStringList(_articleKey, jsonList);
    notifyListeners();
  }

  /// Removes [articleId] from bookmarks.
  Future<void> removeBookmark(int articleId) async {
    final prefs = await _p;
    final jsonList = prefs.getStringList(_articleKey) ?? <String>[];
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
    await prefs.setStringList(_articleKey, jsonList);
    notifyListeners();
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // Blogs
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  /// Returns all bookmarked blogs reconstructed from stored JSON.
  Future<List<Map<String, dynamic>>> getBlogBookmarks() async {
    final prefs = await _p;
    final jsonList = prefs.getStringList(_blogKey) ?? <String>[];
    return jsonList
        .map((s) {
          try {
            final decoded = jsonDecode(s);
            if (decoded is Map<String, dynamic>) {
              return decoded.cast<String, dynamic>();
            }
          } catch (_) {
            // Skip invalid entries.
          }
          return null;
        })
        .whereType<Map<String, dynamic>>()
        .toList();
  }

  /// Returns the set of bookmarked blog IDs.
  Future<Set<int>> getBlogBookmarkIds() async {
    final prefs = await _p;
    final jsonList = prefs.getStringList(_blogKey) ?? <String>[];
    final ids = <int>{};

    for (final s in jsonList) {
      try {
        final decoded = jsonDecode(s);
        if (decoded is Map<String, dynamic>) {
          final id = decoded['id'] as int?;
          if (id != null) {
            ids.add(id);
          }
        }
      } catch (_) {
        // Skip invalid entries.
      }
    }
    return ids;
  }

  /// Returns true if [blogId] is bookmarked.
  Future<bool> isBlogBookmarked(int blogId) async {
    return (await getBlogBookmarkIds()).contains(blogId);
  }

  /// Toggles the bookmark state for a blog [map].
  Future<void> toggleBlogBookmark(Map<String, dynamic> blog) async {
    final id = blog['id'] as int?;
    if (id == null) return;

    final isMarked = await isBlogBookmarked(id);
    if (isMarked) {
      await removeBlogBookmark(id);
    } else {
      await _addBlogBookmark(blog);
    }
  }

  Future<void> _addBlogBookmark(Map<String, dynamic> blog) async {
    final prefs = await _p;
    final jsonList = prefs.getStringList(_blogKey) ?? <String>[];

    final id = blog['id'] as int?;
    final exists = id != null &&
        jsonList.any((s) {
          try {
            final decoded = jsonDecode(s);
            if (decoded is Map<String, dynamic>) {
              return decoded['id'] == id;
            }
          } catch (_) {
            return false;
          }
          return false;
        });

    if (exists) {
      return;
    }

    jsonList.add(jsonEncode(blog));
    await prefs.setStringList(_blogKey, jsonList);
    notifyListeners();
  }

  /// Removes [blogId] from bookmarks.
  Future<void> removeBlogBookmark(int blogId) async {
    final prefs = await _p;
    final jsonList = prefs.getStringList(_blogKey) ?? <String>[];
    jsonList.removeWhere((s) {
      try {
        final decoded = jsonDecode(s);
        if (decoded is Map<String, dynamic>) {
          return decoded['id'] == blogId;
        }
      } catch (_) {
        // Skip invalid entries.
      }
      return false;
    });
    await prefs.setStringList(_blogKey, jsonList);
    notifyListeners();
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // Combined
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  /// Clears all bookmarks (articles and blogs).
  Future<void> clearAll() async {
    final prefs = await _p;
    await prefs.remove(_articleKey);
    await prefs.remove(_blogKey);
    notifyListeners();
  }
}
