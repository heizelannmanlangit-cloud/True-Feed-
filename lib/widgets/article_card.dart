// The card for one story in a list.

import 'package:flutter/material.dart';

import '../models/article.dart';
import 'credibility_chip.dart';

class ArticleCard extends StatelessWidget {
  final Article article;
  final VoidCallback onTap;

  const ArticleCard({super.key, required this.article, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CredibilityChip(credibility: article.credibility),
                  const Spacer(),
                  MatchScore(article: article),
                ],
              ),

              const SizedBox(height: 12),

              Text(
                article.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  height: 1.3,
                  color: Color(0xFF1A1A1A),
                ),
              ),

              const SizedBox(height: 8),

              Text(
                '${article.source} · ${article.timeAgo}',
                style: const TextStyle(fontSize: 13, color: Color(0xFF8C8C8C)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Short bar + "92% match" (prototype style)
class MatchScore extends StatelessWidget {
  final Article article;

  const MatchScore({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    const labelStyle = TextStyle(fontSize: 12, color: Color(0xFF666666));

    // The check failed, so there is no score to show
    if (article.match == 'error') {
      return const Text("Couldn't check", style: labelStyle);
    }

    final percent = article.matchPercent.clamp(0, 100);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 44,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent / 100,
              minHeight: 4,
              backgroundColor: const Color(0xFFD6D5D0),
              color: barColor(article.credibility),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text('$percent% match', style: labelStyle),
      ],
    );
  }
}
