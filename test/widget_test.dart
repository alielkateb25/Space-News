import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:space_news/main.dart';
import 'package:space_news/models/article.dart';
import 'package:space_news/services/api_service.dart';
import 'package:space_news/services/bookmarks_store.dart';
import 'package:space_news/utils/date_format.dart';

Map<String, dynamic> _json(int id, String title) => {
      'id': id,
      'title': title,
      'url': 'https://example.com/$id',
      'image_url': '',
      'news_site': 'SpaceNews',
      'summary': 'Summary $id',
      'published_at': '2026-12-02T12:00:00Z',
    };

MockClient _mockApi(List<Uri> calls) => MockClient((request) async {
      calls.add(request.url);
      final q = request.url.queryParameters['title_contains'];
      final items = q == null
          ? [_json(1, 'Starship flies again'), _json(2, 'NASA picks crew')]
          : [_json(2, 'NASA picks crew')];
      return http.Response(
        jsonEncode({'next': null, 'results': items}),
        200,
      );
    });

void main() {
  test('dates are formatted like "2 Dec 2026"', () {
    expect(formatDate(DateTime(2026, 12, 2, 12)), '2 Dec 2026');
  });

  test('ApiService builds the expected query', () async {
    final calls = <Uri>[];
    final api = ApiService(client: _mockApi(calls));

    final page = await api.fetch(ArticleKind.article, offset: 20, query: 'NASA');

    expect(page.items.single.title, 'NASA picks crew');
    expect(page.hasMore, isFalse);
    expect(calls.single.path, '/v4/articles');
    expect(calls.single.queryParameters,
        {'limit': '20', 'offset': '20', 'title_contains': 'NASA'});
  });

  test('bookmarks survive a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final article = Article.fromJson(_json(7, 'Saved'), kind: ArticleKind.blog);

    await BookmarksStore(prefs).toggle(article);
    final reloaded = BookmarksStore(prefs);

    expect(reloaded.items.single.key, 'blog-7');
    expect(reloaded.items.single.title, 'Saved');
  });

  testWidgets('scrolling to the bottom loads the next page', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final calls = <Uri>[];
    final client = MockClient((request) async {
      calls.add(request.url);
      final offset = int.parse(request.url.queryParameters['offset']!);
      return http.Response(
        jsonEncode({
          'next': offset == 0 ? 'more' : null,
          'results': [
            for (var i = offset; i < offset + 20; i++) _json(i, 'Story $i'),
          ],
        }),
        200,
      );
    });

    await tester.pumpWidget(SpaceNewsApp(
      bookmarks: BookmarksStore(prefs),
      api: ApiService(client: client),
    ));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Story 25'), 500,
        scrollable: find.byType(Scrollable).at(1));
    await tester.pumpAndSettle();

    final newsOffsets = calls
        .where((u) => u.path == '/v4/articles')
        .map((u) => u.queryParameters['offset']);
    expect(newsOffsets, ['0', '20']);
    expect(find.text("You're all caught up"), findsNothing);
  });

  testWidgets('feed shows articles, searches, and bookmarks',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final calls = <Uri>[];
    final bookmarks = BookmarksStore(prefs);

    await tester.pumpWidget(SpaceNewsApp(
      bookmarks: bookmarks,
      api: ApiService(client: _mockApi(calls)),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Starship flies again'), findsOneWidget);
    expect(find.text('SpaceNews · 2 Dec 2026'), findsWidgets);

    // Search by title.
    await tester.enterText(find.byType(TextField).first, 'NASA');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('Starship flies again'), findsNothing);
    expect(find.text('NASA picks crew'), findsOneWidget);

    // Bookmark it and check the Bookmarks tab.
    await tester.tap(find.byTooltip('Bookmark').first);
    await tester.pump();
    expect(bookmarks.items.single.title, 'NASA picks crew');

    await tester.tap(find.text('Bookmarks'));
    await tester.pumpAndSettle();
    expect(find.text('Reading list'), findsOneWidget);
    expect(find.text('NASA picks crew'), findsWidgets);
  });
}
