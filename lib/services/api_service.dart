import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/article.dart';

/// Talks to the Spaceflight News API (https://api.spaceflightnewsapi.net).
class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  static const _host = 'api.spaceflightnewsapi.net';
  static const pageSize = 20;

  final http.Client _client;

  /// GET /v4/{articles|blogs}?limit=20&offset=N[&title_contains=query]
  Future<ArticlePage> fetch(
    ArticleKind kind, {
    int offset = 0,
    String query = '',
  }) async {
    final uri = Uri.https(_host, '/v4/${kind.path}', {
      'limit': '$pageSize',
      'offset': '$offset',
      if (query.trim().isNotEmpty) 'title_contains': query.trim(),
    });

    final response = await _client
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw ApiException('Server returned ${response.statusCode}');
    }

    final body = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final results = (body['results'] as List<dynamic>)
        .map((e) => Article.fromJson(e as Map<String, dynamic>, kind: kind))
        .toList();

    return ArticlePage(items: results, hasMore: body['next'] != null);
  }
}

class ApiException implements Exception {
  ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}
