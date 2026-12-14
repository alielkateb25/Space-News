/// Which Spaceflight News API collection an item comes from.
enum ArticleKind {
  article('articles'),
  blog('blogs');

  const ArticleKind(this.path);

  /// Path segment under /v4/ (e.g. "articles").
  final String path;
}

/// One news article or blog post from the Spaceflight News API.
class Article {
  const Article({
    required this.id,
    required this.kind,
    required this.title,
    required this.url,
    required this.imageUrl,
    required this.newsSite,
    required this.summary,
    required this.publishedAt,
  });

  final int id;
  final ArticleKind kind;
  final String title;
  final String url;
  final String imageUrl;
  final String newsSite;
  final String summary;
  final DateTime publishedAt;

  /// Articles and blogs have separate id sequences, so the kind is part of
  /// the key used for bookmarks.
  String get key => '${kind.name}-$id';

  factory Article.fromJson(Map<String, dynamic> json, {ArticleKind? kind}) {
    return Article(
      id: json['id'] as int,
      kind: kind ??
          ArticleKind.values.firstWhere(
            (k) => k.name == json['kind'],
            orElse: () => ArticleKind.article,
          ),
      title: (json['title'] as String? ?? '').trim(),
      url: json['url'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      newsSite: json['news_site'] as String? ?? '',
      summary: (json['summary'] as String? ?? '').trim(),
      publishedAt:
          DateTime.tryParse(json['published_at'] as String? ?? '') ??
              DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  /// Same field names as the API, plus `kind`, so saved bookmarks can be
  /// read back with [Article.fromJson].
  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'title': title,
        'url': url,
        'image_url': imageUrl,
        'news_site': newsSite,
        'summary': summary,
        'published_at': publishedAt.toIso8601String(),
      };
}

/// One page of results plus whether more pages exist.
class ArticlePage {
  const ArticlePage({required this.items, required this.hasMore});

  final List<Article> items;
  final bool hasMore;
}
