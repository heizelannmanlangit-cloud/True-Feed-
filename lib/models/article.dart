enum Credibility { verified, caution, unverified }

class Article {
  final int id;
  final String title;
  final String source;
  final String timeAgo;
  final String topic;
  final Credibility credibility;
  final int matchPercent;
  final String match;
  final String articleSays;
  final String whyRating;
  final String url;

  const Article({
    required this.id,
    required this.title,
    required this.source,
    required this.timeAgo,
    required this.topic,
    required this.credibility,
    required this.matchPercent,
    this.match = '',
    required this.articleSays,
    required this.whyRating,
    this.url = '',
  });

  String get matchLabel {
    var answer = match;
    // if no answer, use percent
    if (answer.isEmpty) {
      if (matchPercent >= 75) {
        answer = 'yes';
      } else if (matchPercent >= 50) {
        answer = 'partial';
      } else {
        answer = 'no';
      }
    }
    if (answer == 'yes') return 'Matches';
    if (answer == 'partial') return 'Partly matches';
    if (answer == 'no') return "Doesn't match";
    return "Couldn't check";
  }

  String get matchWithPercent {
    if (match == 'error') {
      return matchLabel;
    }
    return '$matchLabel - $matchPercent%';
  }

  @override
  // same id, same article
  bool operator ==(Object other) => other is Article && other.id == id;

  @override
  int get hashCode => id.hashCode;

  // make unverified copy, keep original
  Article markedByReviewer() {
    return Article(
      id: id,
      title: title,
      source: source,
      timeAgo: timeAgo,
      topic: topic,
      credibility: Credibility.unverified,
      matchPercent: matchPercent,
      match: match,
      articleSays: articleSays,
      whyRating: 'A reviewer marked this story Unverified after reports. '
          '$whyRating',
      url: url,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'source': source,
      'timeAgo': timeAgo,
      'topic': topic,
      'credibility': credibility.name,
      'matchPercent': matchPercent,
      'match': match,
      'articleSays': articleSays,
      'whyRating': whyRating,
      'url': url,
    };
  }

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'] as int,
      title: json['title'] as String,
      source: json['source'] as String,
      timeAgo: json['timeAgo'] as String,
      topic: json['topic'] as String,
      credibility: Credibility.values.byName(json['credibility'] as String),
      matchPercent: json['matchPercent'] as int,
      match: (json['match'] as String?) ?? '',
      articleSays: json['articleSays'] as String,
      whyRating: json['whyRating'] as String,
      url: (json['url'] as String?) ?? '',
    );
  }
}
