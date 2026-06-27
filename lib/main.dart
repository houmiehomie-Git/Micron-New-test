import 'dart:convert';
import 'dart:html' as html;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MicronWatchApp());
}

class MicronWatchApp extends StatelessWidget {
  const MicronWatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Micron Watch',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const NewsScreen(),
    );
  }
}

class NewsItem {
  final String title;
  final String publishedAt;
  final String url;

  NewsItem({
    required this.title,
    required this.publishedAt,
    required this.url,
  });

  factory NewsItem.fromJson(Map<String, dynamic> json) {
    return NewsItem(
      title: json['title']?.toString() ?? '',
      publishedAt: json['published_at']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
    );
  }
}

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  final String apiUrl = 'http://localhost:8000/api/v1/micron/latest-news';
  bool loading = true;
  String? error;
  List<NewsItem> news = [];

  @override
  void initState() {
    super.initState();
    loadNews();
  }

  Future<void> loadNews() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final res = await http.get(Uri.parse(apiUrl));
      if (res.statusCode != 200) {
        throw Exception('HTTP ${res.statusCode}');
      }

      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final items = (data['items'] as List<dynamic>? ?? [])
          .map((e) => NewsItem.fromJson(e as Map<String, dynamic>))
          .toList();

      setState(() {
        news = items;
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  void openUrl(String url) {
    if (url.isNotEmpty) {
      html.window.open(url, '_blank');
    }
  }

  Widget loadingCard() {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Text('Načítám novinky z Micron IR...'),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Micron Latest News'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: loadNews,
          ),
        ],
      ),
      body: loading
          ? ListView(
              padding: const EdgeInsets.all(16),
              children: [
                loadingCard(),
                const SizedBox(height: 12),
                loadingCard(),
                const SizedBox(height: 12),
                loadingCard(),
              ],
            )
          : error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Chyba: $error',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      color: Colors.blue.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Zdroj dat: Micron Investor Relations',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...news.map((item) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          title: Text(
                            item.title,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              item.publishedAt.isNotEmpty
                                  ? 'Datum: ${item.publishedAt}
${item.url}'
                                  : item.url,
                            ),
                          ),
                          trailing: const Icon(Icons.open_in_new),
                          onTap: () => openUrl(item.url),
                        ),
                      );
                    }),
                  ],
                ),
    );
  }
}