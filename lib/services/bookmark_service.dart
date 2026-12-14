import 'package:shared_preferences/shared_preferences.dart';

import '../models/article.dart';

/// Persists bookmarked article IDs locally using SharedPreferences.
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

  /// Returns the set of bookmarked article IDs.
  Future<Set<int>> getBookmarks() async {
    final prefs = await _p;
    final ids = prefs.getStringList(_key) ?? <String>[];
    return ids.map(int.parse).toSet();
  }

  /// Returns true if [articleId] is bookmarked.
  Future<bool> isBookmarked(int articleId) async {
    return (await getBookmarks()).contains(articleId);
  }

  /// Toggles the bookmark state for [article].
  Future<void> toggleBookmark(Article article) async {
    final prefs = await _p;
    final ids = (prefs.getStringList(_key) ?? <String>[]).toList();
    final idStr = article.id.toString();

    if (ids.contains(idStr)) {
      ids.remove(idStr);
    } else {
      ids.add(idStr);
    }

    await prefs.setStringList(_key, ids);
  }

  /// Removes [articleId] from bookmarks.
  Future<void> removeBookmark(int articleId) async {
    final prefs = await _p;
    final ids = (prefs.getStringList(_key) ?? <String>[]).toList();
    ids.remove(articleId.toString());
    await prefs.setStringList(_key, ids);
  }

  /// Clears all bookmarks.
  Future<void> clearAll() async {
    final prefs = await _p;
    await prefs.remove(_key);
  }
}
