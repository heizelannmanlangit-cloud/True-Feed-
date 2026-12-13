// Which emails are reviewers.

const List<String> reviewerEmails = [
  'reviewer@truefeed.com',
];

bool isReviewerEmail(String? email) {
  if (email == null) {
    return false;
  }
  return reviewerEmails.contains(email.trim().toLowerCase());
}
