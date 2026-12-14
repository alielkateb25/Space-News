import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/article.dart';

/// The reading list, saved on the device with shared_preferences.
///
/// Each bookmark stores the whole article as JSON, so the list works offline.
class BookmarksStore extends ChangeNotifier {
  BookmarksStore(this._prefs) {
    _load();
  }

  static const _storageKey = 'bookmarks_v1';

  final SharedPreferences _prefs;
  final List<Article> _items = [];

  /// Most recently saved first.
  List<Article> get items => List.unmodifiable(_items);

  bool isSaved(Article article) => _items.any((a) => a.key == article.key);

  Future<void> toggle(Article article) async {
    if (isSaved(article)) {
      _items.removeWhere((a) => a.key == article.key);
    } else {
      _items.insert(0, article);
    }
    notifyListeners();
    await _save();
  }

  void _load() {
    final raw = _prefs.getStringList(_storageKey) ?? const [];
    for (final entry in raw) {
      try {
        _items.add(Article.fromJson(jsonDecode(entry) as Map<String, dynamic>));
      } catch (_) {
        // Skip a corrupted entry rather than losing the whole list.
      }
    }
  }

  Future<void> _save() => _prefs.setStringList(
        _storageKey,
        _items.map((a) => jsonEncode(a.toJson())).toList(),
      );
}

/// Makes the [BookmarksStore] available to every screen and rebuilds
/// dependents when it changes.
class BookmarksScope extends InheritedNotifier<BookmarksStore> {
  const BookmarksScope({
    super.key,
    required BookmarksStore store,
    required super.child,
  }) : super(notifier: store);

  static BookmarksStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BookmarksScope>()!.notifier!;
}
