// Opens a link, reads the page, and builds an Article.

import 'dart:convert';

import 'package:html/dom.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:http/http.dart' as http;

import '../models/article.dart';
import 'headline_checker.dart';
import 'label_rules.dart';

class CheckException implements Exception {
  final String message;
  CheckException(this.message);
}

// Checks a link: reads the page, asks Gemini, builds an Article
class ArticleService {
  Future<Article> checkUrl(String input) async {
    var url = input.trim();
    if (url.isEmpty) {
      throw CheckException('Please paste a link first.');
    }
    if (!url.startsWith('http')) {
      url = 'https://$url';
    }
    final uri = Uri.tryParse(url);
    if (uri == null || uri.host.isEmpty) {
      throw CheckException('That does not look like a link.');
    }

    final response = await http.get(
      uri,
      headers: {
        'User-Agent':
            'Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 '
            '(KHTML, like Gecko) Chrome/120.0 Mobile Safari/537.36',
        'Accept-Language': 'en',
      },
    ).timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw CheckException(
        "Couldn't open that link (error ${response.statusCode}).",
      );
    }

    final page = html_parser.parse(
      utf8.decode(response.bodyBytes, allowMalformed: true),
    );

    var headline = _metaContent(page, 'og:title');
    headline ??= page.querySelector('title')?.text.trim();
    if (headline == null || headline.isEmpty) {
      throw CheckException("Couldn't find a headline on that page.");
    }

    final host = uri.host.toLowerCase().replaceFirst('www.', '');
    final source = _metaContent(page, 'og:site_name') ?? host;

    var text = _readParagraphs(page);
    if (text.length < 200) {
      final description = _metaContent(page, 'og:description');
      if (description != null && description.length > text.length) {
        text = description;
      }
    }
    if (text.length < 80) {
      throw CheckException(
        "Couldn't read this article. It may be paywalled or blocked. "
        'Try another link.',
      );
    }

    final result = await checkHeadline(headline, text);

    final match = result.score;

    // What the article says: Gemini's short summary of the page.
    // If there is none (e.g. the check failed), use the opening paragraphs.
    var articleSays = result.summary;
    if (articleSays.isEmpty) {
      articleSays = text.split('\n').take(2).join('\n\n');
      if (articleSays.length > 400) {
        articleSays = '${articleSays.substring(0, 400)}...';
      }
    }

    final credibility = decideLabel(host, match);
    final sourceNote = isTrustedSource(host)
        ? 'Trusted source ($host).'
        : 'Source not in our rated list ($host).';

    return Article(
      id: DateTime.now().millisecondsSinceEpoch,
      title: headline,
      source: source,
      timeAgo: 'Just now',
      topic: 'Other',
      credibility: credibility,
      matchPercent: match,
      match: result.match,
      articleSays: articleSays,
      whyRating: result.match == 'error'
          ? 'Could not check: ${result.reason}'
          : '$sourceNote ${result.reason}',
      url: url,
    );
  }

  String? _metaContent(Document page, String property) {
    final tag = page.querySelector('meta[property="$property"]');
    final value = tag?.attributes['content']?.trim();
    if (value == null || value.isEmpty) {
      return null;
    }
    return value;
  }

  String _readParagraphs(Document page) {
    var paragraphs = page.querySelectorAll('article p');
    if (paragraphs.isEmpty) {
      paragraphs = page.querySelectorAll('p');
    }

    final lines = <String>[];
    for (final p in paragraphs) {
      final line = p.text.trim();
      if (line.length > 40) {
        lines.add(line);
      }
    }

    final text = lines.join('\n');
    if (text.length > 6000) {
      return text.substring(0, 6000);
    }
    return text;
  }
}
