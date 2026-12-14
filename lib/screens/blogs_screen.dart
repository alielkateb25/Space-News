import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../services/api_service.dart';

/// Blogs tab (bonus): lists blogs from /v4/blogs.
class BlogsScreen extends StatefulWidget {
  const BlogsScreen({super.key});

  @override
  State<BlogsScreen> createState() => _BlogsScreenState();
}

class _BlogsScreenState extends State<BlogsScreen> {
  final ApiService _api = ApiService();

  final List<Map<String, dynamic>> _blogs = [];
  bool _isLoading = true;
  int _offset = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadBlogs();
  }

  @override
  void dispose() {
    _api.dispose();
    super.dispose();
  }

  Future<void> _loadBlogs({bool reset = false}) async {
    if (reset) {
      _offset = 0;
      _blogs.clear();
    }
    setState(() => _isLoading = true);

    try {
      final fetched = await _api.fetchBlogs(
        limit: 20,
        offset: _offset,
      );
      if (mounted) {
        setState(() {
          _blogs.addAll(fetched);
          _offset += fetched.length;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  String _formatDate(dynamic value) {
    if (value == null) return '';
    try {
      final date = DateTime.tryParse(value.toString());
      if (date == null) return value.toString();
      return DateFormat('d MMM y', 'en_US').format(date);
    } catch (_) {
      return value.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Blogs'),
        centerTitle: true,
        backgroundColor: const Color(0xFF0B1026),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.blueAccent))
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline,
                          color: Colors.redAccent, size: 48),
                      const SizedBox(height: 16),
                      Text(
                        'Failed to load blogs',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 16),
                      ),
                    ],
                  ),
                )
              : _blogs.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.rss_feed,
                              color: Colors.grey, size: 64),
                          const SizedBox(height: 16),
                          Text(
                            'No blogs found',
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 18,
                                fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: _blogs.length,
                      itemBuilder: (context, index) {
                        final blog = _blogs[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          color: const Color(0xFF121933),
                          child: ListTile(
                            title: Text(
                              blog['title'] ?? 'Untitled',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Row(
                                children: [
                                  Text(
                                    blog['site_name'] ?? blog['news_site'] ?? '',
                                    style: TextStyle(
                                      color: Colors.blueAccent.withValues(
                                          alpha: 0.9),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    width: 4,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: Colors.grey.withValues(alpha: 0.5),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _formatDate(blog['published_at']),
                                    style: TextStyle(
                                      color: Colors.grey.withValues(alpha: 0.6),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            trailing:
                                const Icon(Icons.chevron_right, color: Colors.grey),
                            onTap: () {
                              final url = blog['url'];
                              if (url != null) {
                                // Open in browser if url_launcher is available
                                // For now, just show a snackbar.
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Open: $url'),
                                  ),
                                );
                              }
                            },
                          ),
                        );
                      },
                    ),
    );
  }
}
