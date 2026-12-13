// The sample stories shown in the feed.

import '../models/article.dart';

const List<Article> sampleArticles = [
  Article(
    id: 1,
    title: 'Senate passes new tuition subsidy bill',
    source: 'Metro Daily News (sample)',
    timeAgo: '2h ago',
    topic: 'Education',
    credibility: Credibility.verified,
    matchPercent: 92,
    articleSays: 'Senate passes new tuition subsidy bill',
    whyRating: 'Trusted source. Other outlets report the same thing.',
  ),
  Article(
    id: 2,
    title: 'Shock claim: Mayor supports pax silica',
    source: 'cebuupdates.blog (sample)',
    timeAgo: '3h ago',
    topic: 'Politics',
    credibility: Credibility.caution,
    matchPercent: 41,
    articleSays: 'Mayor supports AI in education',
    whyRating: 'Source has a mixed record.',
  ),
  Article(
    id: 3,
    title: 'Cebu university to ban all group chats, student says',
    source: 'campuschismis.page (sample)',
    timeAgo: '5h ago',
    topic: 'Local',
    credibility: Credibility.unverified,
    matchPercent: 12,
    articleSays: 'Students are reminded to follow the online conduct policy',
    whyRating: 'Headline does not match the article.',
  ),
  Article(
    id: 4,
    title: 'Cebu City council approves bike lanes',
    source: 'Visayas Herald (sample)',
    timeAgo: '1d ago',
    topic: 'Local',
    credibility: Credibility.verified,
    matchPercent: 88,
    articleSays: 'Cebu City council approves bike lanes on three main roads',
    whyRating: 'Trusted source. Headline matches the article.',
  ),
];
