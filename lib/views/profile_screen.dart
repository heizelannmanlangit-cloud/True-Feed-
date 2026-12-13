// User info, counts, my reports, and log out.

import 'package:flutter/material.dart';

import '../models/article.dart';
import '../models/report.dart';
import '../viewmodels/feed_view_model.dart';
import 'article_screen.dart';

class ProfileScreen extends StatelessWidget {
  final FeedViewModel viewModel;
  final String userName;
  final String userEmail;
  final bool isReviewer;
  final VoidCallback onLogout;

  const ProfileScreen({
    super.key,
    required this.viewModel,
    required this.userName,
    required this.userEmail,
    required this.isReviewer,
    required this.onLogout,
  });

  // "Aldan Mahinay" -> "AM", "nate" -> "N"
  String get initials {
    String letters = '';
    for (final word in userName.trim().split(' ')) {
      if (word.isNotEmpty && letters.length < 2) {
        letters += word[0].toUpperCase();
      }
    }
    if (letters.isEmpty) {
      return '?';
    }
    return letters;
  }

  // Find the story a report is about, so it can be opened
  Article? _articleFor(Report report) {
    for (final article in viewModel.articles) {
      if (article.id == report.articleId) {
        return article;
      }
    }
    return null;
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
          final savedCount = viewModel.savedArticles.length;
          // Stories from "Check a link" have a real URL; samples don't
          final checkedCount =
              viewModel.articles.where((a) => a.url.isNotEmpty).length;
          final myReports = viewModel.reports
              .where((r) => r.reportedBy == userEmail)
              .toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            children: [
              const Text(
                'Profile',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // Avatar, name, email, role
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: const Color(0xFFEDECE8),
                      child: Text(
                        initials,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      userName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      userEmail,
                      style: const TextStyle(color: Color(0xFF8C8C8C)),
                    ),
                    const SizedBox(height: 8),
                    _RoleBadge(isReviewer: isReviewer),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Stats row
              Row(
                children: [
                  _StatBox(number: savedCount, label: 'Saved'),
                  const SizedBox(width: 8),
                  _StatBox(number: checkedCount, label: 'Links checked'),
                  const SizedBox(width: 8),
                  _StatBox(number: myReports.length, label: 'Reports'),
                ],
              ),

              const SizedBox(height: 28),

              const Text(
                'My reports',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              if (myReports.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'No reports yet. Use Report on an article if its '
                    'headline looks wrong.',
                    style: TextStyle(color: Color(0xFF666666)),
                  ),
                )
              else
                for (final report in myReports)
                  _ReportTile(
                    report: report,
                    onTap: () {
                      final article = _articleFor(report);
                      if (article == null) {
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
                    },
                  ),

              const SizedBox(height: 28),

              OutlinedButton.icon(
                onPressed: onLogout,
                icon: const Icon(Icons.logout),
                label: const Text('Log out'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// "User" or "Reviewer" badge under the email
class _RoleBadge extends StatelessWidget {
  final bool isReviewer;

  const _RoleBadge({required this.isReviewer});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isReviewer ? const Color(0xFF1A1A1A) : const Color(0xFFEDECE8),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        isReviewer ? 'Reviewer' : 'User',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: isReviewer ? Colors.white : const Color(0xFF1A1A1A),
        ),
      ),
    );
  }
}

// One box in the stats row, e.g. "3 / Saved"
class _StatBox extends StatelessWidget {
  final int number;
  final String label;

  const _StatBox({required this.number, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFD6D5D0)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              '$number',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Color(0xFF8C8C8C)),
            ),
          ],
        ),
      ),
    );
  }
}

// A report the user sent that is still waiting for a reviewer
class _ReportTile extends StatelessWidget {
  final Report report;
  final VoidCallback onTap;

  const _ReportTile({required this.report, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.articleTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      report.reasons.join(', '),
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF666666),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Row(
                      children: [
                        Icon(
                          Icons.hourglass_empty,
                          size: 14,
                          color: Color(0xFF7A5200),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Pending review',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF7A5200),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Color(0xFF8C8C8C)),
            ],
          ),
        ),
      ),
    );
  }
}
