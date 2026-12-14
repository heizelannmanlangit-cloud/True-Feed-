import '../models/article.dart';

const List<String> trustedSources = [
  'rappler.com',
  'inquirer.net',
  'philstar.com',
  'gmanetwork.com',
  'abs-cbn.com',
  'cnnphilippines.com',
  'pna.gov.ph',
  'mb.com.ph',
  'manilatimes.net',
  'sunstar.com.ph',
  'verafiles.org',
  'pcij.org',
  'bbc.com',
  'bbc.co.uk',
  'reuters.com',
  'apnews.com',
  'aljazeera.com',
  'theguardian.com',
  'nytimes.com',
];

bool isTrustedSource(String host) {
  final name = host.toLowerCase().replaceFirst('www.', '');
  for (final site in trustedSources) {
    if (name == site || name.endsWith('.$site')) {
      return true;
    }
  }
  return false;
}

// how to pick label
// below 40 = unverified
// trusted and 80+ = verified
// trusted or 70+ = caution, else unverified
Credibility decideLabel(String host, int matchPercent) {
  final trusted = isTrustedSource(host);

  if (matchPercent < 40) {
    return Credibility.unverified;
  }
  if (trusted && matchPercent >= 80) {
    return Credibility.verified;
  }
  if (trusted || matchPercent >= 70) {
    return Credibility.caution;
  }
  return Credibility.unverified;
}
