// Home: feed summary and list of stories.

import 'package:flutter/material.dart';

import '../models/article.dart';
import '../viewmodels/feed_view_model.dart';
import '../widgets/article_card.dart';
import '../widgets/credibility_chip.dart';
import 'article_screen.dart';
import 'saved_screen.dart';

class HomeScreen extends StatelessWidget {
  final FeedViewModel viewModel;

  const HomeScreen({super.key, required this.viewModel});

  // One number in the summary card. Tap it to filter, tap again to show all.
  Widget countBox(Credibility value) {
    final count =
        viewModel.articles.where((a) => a.credibility == value).length;
    final selected = viewModel.filter == value;

    return Expanded(
      child: InkWell(
        onTap: () => viewModel.setFilter(selected ? null : value),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: backgroundColor(value),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? textColor(value) : backgroundColor(value),
              width: 2,
            ),
          ),
          child: Column(
            children: [
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: textColor(value),
                ),
              ),
              Text(
                labelText(value),
                style: TextStyle(fontSize: 12, color: textColor(value)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'TRUE FEED',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: [
          IconButton(
            tooltip: 'Saved articles',
            icon: const Icon(Icons.bookmark_border),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (savedContext) => SavedScreen(
                    viewModel: viewModel,
                    onBrowseFeed: () => Navigator.pop(savedContext),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, child) {
          final articles = viewModel.feedArticles;
          final filter = viewModel.filter;

          return Column(
            children: [
              Card(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      const Text(
                        'Feed summary',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          countBox(Credibility.verified),
                          countBox(Credibility.caution),
                          countBox(Credibility.unverified),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        filter == null
                            ? 'Tap a box to filter the stories'
                            : 'Tap it again to show all stories',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: articles.isEmpty
                    ? const Center(child: Text('No stories with this label.'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: articles.length,
                        itemBuilder: (context, index) {
                          final article = articles[index];
                          return ArticleCard(
                            article: article,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ArticleScreen(
                                    article: article,
                                    viewModel: viewModel,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
