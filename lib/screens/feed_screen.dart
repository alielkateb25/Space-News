import 'dart:async';

import 'package:flutter/material.dart';

import '../models/article.dart';
import '../services/api_service.dart';
import '../widgets/article_card.dart';

/// News or Blogs feed: search by title, pull-to-refresh, infinite scroll.
class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key, required this.kind, required this.api});

  final ArticleKind kind;
  final ApiService api;

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final _scroll = ScrollController();
  final _search = TextEditingController();
  Timer? _debounce;

  final List<Article> _items = [];
  String _query = '';
  bool _hasMore = true;
  bool _loading = false; // first page
  bool _loadingMore = false; // next pages
  String? _error;

  /// Bumped on every new search/refresh so late responses from an older
  /// request are ignored.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _refresh();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final generation = ++_generation;
    setState(() {
      _loading = true;
      _loadingMore = false;
      _error = null;
    });
    try {
      final page = await widget.api.fetch(widget.kind, query: _query);
      if (!mounted || generation != _generation) return;
      setState(() {
        _items
          ..clear()
          ..addAll(page.items);
        _hasMore = page.hasMore;
      });
    } catch (e) {
      debugPrint('Feed load failed: $e');
      if (!mounted || generation != _generation) return;
      setState(() => _error = 'Could not load news. Check your connection.');
    } finally {
      if (mounted && generation == _generation) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _loadMore() async {
    if (_loading || _loadingMore || !_hasMore || _error != null) return;
    final generation = _generation;
    setState(() => _loadingMore = true);
    try {
      final page = await widget.api.fetch(
        widget.kind,
        query: _query,
        offset: _items.length,
      );
      if (!mounted || generation != _generation) return;
      // New articles published while scrolling shift the offsets, so the
      // next page can repeat items we already have.
      final known = _items.map((a) => a.id).toSet();
      setState(() {
        _items.addAll(page.items.where((a) => !known.contains(a.id)));
        _hasMore = page.hasMore;
      });
    } catch (_) {
      if (!mounted || generation != _generation) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not load more articles')),
      );
    } finally {
      if (mounted && generation == _generation) {
        setState(() => _loadingMore = false);
      }
    }
  }

  void _onScroll() {
    if (_scroll.position.extentAfter < 600) _loadMore();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _runSearch(value);
    });
    setState(() {}); // show/hide the clear button
  }

  void _runSearch(String value) {
    _debounce?.cancel();
    final query = value.trim();
    if (query == _query) return;
    _query = query;
    if (_scroll.hasClients) _scroll.jumpTo(0);
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: SearchBar(
            controller: _search,
            hintText: widget.kind == ArticleKind.blog
                ? 'Search blogs by title'
                : 'Search news by title (e.g. NASA)',
            leading: const Icon(Icons.search),
            trailing: [
              if (_search.text.isNotEmpty)
                IconButton(
                  tooltip: 'Clear',
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    _search.clear();
                    _runSearch('');
                    setState(() {});
                  },
                ),
            ],
            onChanged: _onSearchChanged,
            onSubmitted: _runSearch,
            elevation: const WidgetStatePropertyAll(0),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: _buildList(context),
          ),
        ),
      ],
    );
  }

  Widget _buildList(BuildContext context) {
    // Every state is scrollable so pull-to-refresh always works.
    if (_loading && _items.isEmpty) {
      return const _Message(child: CircularProgressIndicator());
    }
    if (_error != null && _items.isEmpty) {
      return _Message(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48),
            const SizedBox(height: 12),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.tonal(onPressed: _refresh, child: const Text('Retry')),
          ],
        ),
      );
    }
    if (_items.isEmpty) {
      return _Message(
        child: Text(
          _query.isEmpty ? 'Nothing here yet.' : 'No results for "$_query".',
        ),
      );
    }

    return ListView.builder(
      controller: _scroll,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: _items.length + 1,
      itemBuilder: (context, index) {
        if (index < _items.length) {
          return ArticleCard(article: _items[index]);
        }
        // Footer: spinner while loading the next page, or end marker.
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: _hasMore
                ? const CircularProgressIndicator()
                : Text(
                    "You're all caught up",
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
          ),
        );
      },
    );
  }
}

/// Centered message that can still be pulled to refresh.
class _Message extends StatelessWidget {
  const _Message({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: constraints.maxHeight,
            child: Center(
              child: Padding(padding: const EdgeInsets.all(32), child: child),
            ),
          ),
        ],
      ),
    );
  }
}
