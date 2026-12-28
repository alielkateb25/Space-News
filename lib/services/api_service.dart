import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/article.dart';

/// Client for the Spaceflight News API (https://api.spaceflightnewsapi.net/).
class ApiService {
  static const String _baseUrl = 'https://api.spaceflightnewsapi.net/v4';

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Fetches a page of articles.
  ///
  /// [limit] number of items per page, [offset] for pagination.
  /// [query] optional title search string (maps to ?title_contains=).
  Future<List<Article>> fetchArticles({
    int limit = 20,
    int offset = 0,
    String? query,
  }) async {
    final uri = Uri.parse('$_baseUrl/articles/').replace(queryParameters: {
      'limit': limit.toString(),
      'offset': offset.toString(),
      if (query != null && query.isNotEmpty) 'title_contains': query,
    });

    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Failed to load articles: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final results = data['results'] as List<dynamic>;
    return results.map((e) => Article.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Fetches a page of blogs (bonus tab).
  Future<List<Map<String, dynamic>>> fetchBlogs({
    int limit = 20,
    int offset = 0,
  }) async {
    final uri = Uri.parse('$_baseUrl/blogs/').replace(queryParameters: {
      'limit': limit.toString(),
      'offset': offset.toString(),
    });

    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Failed to load blogs: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final results = data['results'] as List<dynamic>;
    return results.cast<Map<String, dynamic>>();
  }

  void dispose() {
    _client.close();
  }
}
