import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../news/services/news_service.dart';

class NewsDetailScreen extends StatelessWidget {
  final NewsArticle article;

  const NewsDetailScreen({super.key, required this.article});

  Future<void> _openInBrowser(BuildContext context) async {
    if (article.url.isEmpty) return;
    final uri = Uri.parse(article.url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text(
          'Article',
          style: TextStyle(
            color: Color(0xFF4DB6A4),
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF4DB6A4)),
        actions: [
          // Open in browser button
          IconButton(
            icon: const Icon(
              Icons.open_in_browser,
              color: Color(0xFF4DB6A4),
            ),
            onPressed: () => _openInBrowser(context),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // ── Image ──────────────────────────────
                  if (article.imageUrl.isNotEmpty)
                    CachedNetworkImage(
                      imageUrl: article.imageUrl,
                      height: 220,
                      width: double.infinity,

                      fit: BoxFit.cover,

                      placeholder: (context, url) => Container(

                        height: 220,
                        color: const Color(0xFF4DB6A4).withOpacity(0.1),


                        child: const Center(

                          child: CircularProgressIndicator(
                            color: Color(0xFF4DB6A4),
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        height: 120,
                        color: const Color(0xFF4DB6A4).withOpacity(0.1),
                        child: const Center(
                          child: Icon(
                            Icons.newspaper,
                            color: Color(0xFF4DB6A4),
                            size: 48,
                          ),
                        ),
                      ),
                    ),

                  //  Content
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        // Source + Date
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF4DB6A4)
                                    .withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                article.source,
                                style: const TextStyle(
                                  color: Color(0xFF4DB6A4),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              _formatDate(article.publishedAt),
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Title
                        Text(
                          article.title,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            height: 1.3,
                          ),
                        ),

                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 16),

                        // Description
                        Text(
                          article.description,
                          style: const TextStyle(
                            fontSize: 15,
                            height: 1.6,
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Read full article button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4DB6A4),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () => _openInBrowser(context),
                            icon: const Icon(Icons.open_in_browser, size: 18),
                            label: const Text(
                              'Read Full Article',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Note about full article
                        Center(
                          child: Text(
                            'Tap above to read the complete article\nin your browser',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.grey.withOpacity(0.8),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
