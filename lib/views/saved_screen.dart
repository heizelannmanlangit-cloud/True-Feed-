// Saved stories.

import 'package:flutter/material.dart';

import '../models/article.dart';
import '../viewmodels/feed_view_model.dart';
import '../widgets/article_card.dart';
import 'article_screen.dart';

class SavedScreen extends StatelessWidget {
  final FeedViewModel viewModel;
  final VoidCallback onBrowseFeed;

  const SavedScreen({
    super.key,
    required this.viewModel,
    required this.onBrowseFeed,
  });

  // Swipe a card away: unsave it, with an Undo option
  void _remove(BuildContext context, Article article) {
    viewModel.toggleSaved(article);

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: const Text('Removed from Saved'),
        action: SnackBarAction(
          label: 'UNDO',
          textColor: Colors.white,
          onPressed: () {
            if (!viewModel.isSaved(article)) {
              viewModel.toggleSaved(article);
            }
          },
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
      ),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, child) {
          final saved = viewModel.savedArticles;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 20, 16, 0),
                child: Text(
                  'Saved',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),

              if (saved.isEmpty)
                Expanded(child: _emptyView())
              else ...[
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: _SavedPill(),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: saved.length,
                    itemBuilder: (context, index) {
                      final article = saved[index];
                      return Dismissible(
                        key: ValueKey(article.id),
                        direction: DismissDirection.endToStart,
                        background: const _RemoveBackground(),
                        onDismissed: (_) => _remove(context, article),
                        child: ArticleCard(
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
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _emptyView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: Color(0xFFEDECE8),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.bookmark_border, size: 28),
            ),
            const SizedBox(height: 16),
            const Text(
              'No saved articles yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap Save on any article to read it later.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF666666)),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onBrowseFeed,
                child: const Text('Browse feed'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Small green pill: "• Saved on this phone"
class _SavedPill extends StatelessWidget {
  const _SavedPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE6F3EC),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 6, color: Color(0xFF1E6B3F)),
          SizedBox(width: 6),
          Text(
            'Saved on this phone',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E6B3F),
            ),
          ),
        ],
      ),
    );
  }
}

// Red area shown behind a card while swiping it left
class _RemoveBackground extends StatelessWidget {
  const _RemoveBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.only(right: 24),
      alignment: Alignment.centerRight,
      decoration: BoxDecoration(
        color: const Color(0xFFF8E3E0),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.delete_outline, color: Color(0xFFA32A1F)),
          SizedBox(height: 2),
          Text(
            'Remove',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFFA32A1F),
            ),
          ),
        ],
      ),
    );
  }
}
