// Reviewers handle reports here.

import 'package:flutter/material.dart';

import '../models/article.dart';
import '../models/report.dart';
import '../viewmodels/feed_view_model.dart';
import 'article_screen.dart';

class ReviewScreen extends StatelessWidget {
  final FeedViewModel viewModel;

  const ReviewScreen({super.key, required this.viewModel});

  // Find the story a report is about, so the reviewer can open it
  Article? _articleFor(Report report) {
    for (final article in viewModel.articles) {
      if (article.id == report.articleId) {
        return article;
      }
    }
    return null;
  }

  void _openArticle(BuildContext context, Report report) {
    final article = _articleFor(report);
    if (article == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This story is no longer on this phone.'),
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ArticleScreen(
          article: article,
          viewModel: viewModel,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!viewModel.isReviewer) {
      return Scaffold(
        appBar: AppBar(title: const Text('Reviews')),
        body: const Center(child: Text('Only reviewers can open this screen.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Reports to review')),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, child) {
          final reports = viewModel.reports;

          if (reports.isEmpty) {
            return const Center(child: Text('No reports to review.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: reports.length,
            itemBuilder: (context, index) {
              final report = reports[index];
              
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _openArticle(context, report),
                  child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        report.articleTitle,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          ),
                         ),

                      const SizedBox(height: 8),

                      Text('Reasons: ${report.reasons.join(', ')}'),
                        if (report.comment.isNotEmpty) ...[
                         const SizedBox(height: 4),
                          Text('Comment: ${report.comment}'),
                        ],

                      const SizedBox(height: 4),

                        Text(
                          'Reported by ${report.reportedBy}',
                          style: const TextStyle(color: Colors.grey),
                        ),

                      const SizedBox(height: 8),

                      const Row(
                        children: [
                          Text(
                            'View article and headline check',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(Icons.chevron_right, size: 18),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          OutlinedButton(
                            onPressed: () => viewModel.dismissReport(report),
                            child: const Text('Dismiss'),
                          ),
                          const SizedBox(width: 12),
                          FilledButton(
                            onPressed: () => viewModel.markUnverified(report),
                            child: const Text('Mark Unverified'),
                          ),
                          ],
                         ),
                      ],
                    ),
                  ),
                ),
               );
            },
            );
        },
      ),
    );
  }
}
