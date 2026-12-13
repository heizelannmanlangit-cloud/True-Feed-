// Search stories or check a pasted link.

import 'package:flutter/material.dart';

import '../models/article.dart';
import '../viewmodels/feed_view_model.dart';
import '../widgets/article_card.dart';
import 'article_screen.dart';

class SearchScreen extends StatefulWidget {
  final FeedViewModel viewModel;

  const SearchScreen({super.key, required this.viewModel});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController searchController;

  @override
  void initState() {
    super.initState();
    searchController = TextEditingController(text: widget.viewModel.query);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void onTextChanged(String value) {
    widget.viewModel.clearError();
    widget.viewModel.setQuery(value);
  }

  void clearSearch() {
    searchController.clear();
    onTextChanged('');
  }

  bool looksLikeLink(String text) {
    final value = text.trim();
    if (value.contains(' ')) {
      return false;
    }
    return value.startsWith('http') || value.contains('.');
  }

  void openArticle(Article article) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ArticleScreen(article: article, viewModel: widget.viewModel),
      ),
    );
  }

  Future<void> checkLink() async {
    final article = await widget.viewModel.checkLink(searchController.text);

    if (article != null && mounted) {
      searchController.clear();
      widget.viewModel.setQuery('');
      openArticle(article);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;

    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, child) {
          final text = viewModel.query.trim();
          final results = viewModel.searchResults;
          final isLink = looksLikeLink(text);
          final checking = viewModel.isChecking;
          final error = viewModel.errorMessage;

          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: searchController,
                  enabled: !checking,
                  onChanged: onTextChanged,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Search or paste a link',
                    suffixIcon: text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: clearSearch,
                          ),
                  ),
                ),
              ),

              if (isLink)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: FilledButton.icon(
                    onPressed: checking ? null : checkLink,
                    icon: const Icon(Icons.add_link),
                    label: Text(
                      checking ? 'Reading the article...' : 'Check this link',
                    ),
                  ),
                ),

              if (error != null && isLink)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Text(error, style: const TextStyle(color: Colors.red)),
                ),

              if (text.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(Icons.search, size: 48, color: Colors.grey),
                      SizedBox(height: 12),
                      Text(
                        'Look up a headline, source, or topic.\n'
                        'You can also paste a news link to check it.',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else if (!isLink || results.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    results.length == 1
                        ? '1 story found'
                        : '${results.length} stories found',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
                for (final article in results)
                  ArticleCard(
                    article: article,
                    onTap: () => openArticle(article),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}
