import 'package:intl/intl.dart';

/// A space news article returned by the Spaceflight News API.
class Article {
  final int id;
  final String title;
  final String? imageUrl;
  final String newsSite;
  final String summary;
  final String url;
  final DateTime publishedAt;
  final List<String> authors;

  Article({
    required this.id,
    required this.title,
    this.imageUrl,
    required this.newsSite,
    required this.summary,
    required this.url,
    required this.publishedAt,
    this.authors = const [],
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      imageUrl: json['image_url'] as String?,
      newsSite: json['news_site'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      url: json['url'] as String? ?? '',
      publishedAt: DateTime.tryParse(json['published_at'] as String? ?? '') ??
          DateTime.now(),
      authors: (json['authors'] as List<dynamic>?)
              ?.map((a) => (a as Map).containsKey('name')
                  ? (a['name'] as String? ?? '')
                  : '')
              .toList() ??
          [],
    );
  }

  /// Formats the publication date as "2 Dec 2026".
  String get formattedDate {
    return DateFormat('d MMM y', 'en_US').format(publishedAt);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'image_url': imageUrl,
      'news_site': newsSite,
      'summary': summary,
      'url': url,
      'published_at': publishedAt.toIso8601String(),
      'authors': authors.map((a) => {'name': a}).toList(),
    };
  }
}
