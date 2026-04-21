import 'dart:convert';
import 'package:http/http.dart' as http;

class NewsArticle {
  final String title;
  final String description;
  final String url;
  final String imageUrl;
  final String source;
  final String publishedAt;

  NewsArticle({
    required this.title,
    required this.description,
    required this.url,
    required this.imageUrl,
    required this.source,
    required this.publishedAt,
  });

  // Convert JSON to NewsArticle object
  factory NewsArticle.fromJson(Map<String, dynamic> json) {
    return NewsArticle(
      title: json['title'] ?? 'No title',
      description: json['description'] ?? 'No description',
      url: json['url'] ?? '',
      imageUrl: json['urlToImage'] ?? '',
      source: json['source']['name'] ?? 'Unknown',
      publishedAt: json['publishedAt'] ?? '',
    );
  }
}

class NewsService {
  static const String _apiKey = '4b5efb7c226747bb9ebf172998861ad1';

  Future<List<NewsArticle>> getCurrencyNews() async {
    try {
      final url = Uri.parse(
        'https://newsapi.org/v2/everything'
            '?q=currency+exchange+forex'
            '&language=en'
            '&sortBy=publishedAt'
            '&pageSize=20'
            '&apiKey=$_apiKey',
      );

      final response = await http
          .get(url)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['status'] == 'ok') {
          final articles = data['articles'] as List;

          // Convert each article and filter out ones with no title
          return articles
              .map((a) => NewsArticle.fromJson(a))
              .where((a) =>
          a.title != 'No title' &&
              a.title != '[Removed]' &&
              a.description != 'No description')
              .toList();
        }
      }
      return [];
    } catch (e) {
      print('News error: $e');
      return [];
    }
  }
}