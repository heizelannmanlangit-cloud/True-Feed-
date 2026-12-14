import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class MatchResult {
  final String match;
  final String reason;
  final int score;
  final String summary; // short summary of article

  MatchResult(this.match, this.reason, [this.score = 0, this.summary = '']);
}

// run: flutter run --dart-define=GEMINI_KEY=our_key
const String geminiKey = String.fromEnvironment('GEMINI_KEY');

// if model busy, try next
const String mainModel = 'gemini-3.5-flash-lite';
const String backupModel = 'gemini-3.8-flash';
const String thirdModel = 'gemini-3.6-flash';

Future<MatchResult> checkHeadline(String headline, String article) async {
  if (geminiKey.isEmpty) {
    return MatchResult(
      'error',
      'No Gemini key. Run the app with --dart-define=GEMINI_KEY=your_key',
    );
  }

  var shortArticle = article;
  // only send first 5000 letters
  if (shortArticle.length > 5000) {
    shortArticle = shortArticle.substring(0, 5000);
  }

  final prompt = '''
Compare this news headline with the article below.
You are a strict fact-checking editor. Ask what an ordinary reader would
believe after reading only the headline, then check whether the article
actually establishes it.

Headline: $headline

Article:
$shortArticle

Rules:
- Support must be stated in the article. Do not fill gaps with your own guesses.
- Related is not the same. Preparing for, discussing, or being open to
  something does not mean pursuing, endorsing, or committing to it.
- If the headline suggests a person or group supports, plans, or is pursuing
  something, the article must clearly show that exact thing.
- The writer's own framing is weaker than what the people involved said or did.
  A quote only supports what it actually says.
- A headline is misleading if a reader could assume a commitment, decision,
  or result that the article does not establish.

Score by these ranges:
- "yes" = 80 to 100: everything the headline suggests is clearly established
- "partial" = 40 to 79: the topic is right but the headline says or implies more
- "no" = 0 to 39: the article contradicts it or does not support the main claim
If you are unsure between two answers, choose the lower one.

Also write a short summary of what the article actually reports:
2 to 3 plain sentences with the main facts (who, what, when, where).
Only use what is in the article. Do not add outside facts or opinions.

Before scoring, write in "unsupported" anything the headline says or implies
that the article does not clearly establish. If there is nothing, write "none".

Example of a mistake you must not make:
Headline: "Mayor eyes town as airport hub"
Article: the mayor says the town is training workers for aviation jobs. The
planned airport hub is in another province.
Correct: "partial", score 55, unsupported "eyes town as hub". The mayor never
says he wants the town to be the hub. An opening line by the writer saying he
is "positioning" the town is not proof either.

So when a headline says a person wants, eyes, backs, or plans something, find
where that person says or does exactly that. If you cannot, put it in
"unsupported" and do not answer "yes".

How to write "reason":
- If the answer is "partial" or "no", use this pattern:
  "The headline can be misleading because it suggests ..., when the article
  actually ... It can make readers assume ..., which the article does not
  establish."
- If the answer is "yes", start with "The headline is accurate because" and
  say what in the article establishes it.

Reply in JSON only:
{"unsupported": "words or none", "match": "yes" or "partial" or "no", "score": a number from 0 to 100, "reason": "1 to 3 sentences", "summary": "2 to 3 sentences"}
''';

  try {
    var response = await sendToGemini(mainModel, prompt);
    var usedBackup = false;

    var retries = 0;
    while ((response.statusCode == 429 || response.statusCode == 503) &&
        retries < 2) {
      retries++;
      debugPrint('Gemini busy. Retry $retries of 2 in 2 seconds...');
      await Future.delayed(const Duration(seconds: 2));
      response = await sendToGemini(mainModel, prompt);
    }

    if (response.statusCode != 200) {
      debugPrint('Main model failed. Trying backup model $backupModel...');
      response = await sendToGemini(backupModel, prompt);
      usedBackup = true;
    }
    if (response.statusCode != 200) {
      debugPrint('Backup model failed. Trying third model $thirdModel...');
      response = await sendToGemini(thirdModel, prompt);
    }
    if (response.statusCode != 200) {
      return statusError(response.statusCode);
    }

    var data = jsonDecode(utf8.decode(response.bodyBytes));
    var answerText = getAnswerText(data);

    if (answerText == null && !usedBackup) {
      debugPrint('Empty or blocked answer. Trying backup model $backupModel...');
      response = await sendToGemini(backupModel, prompt);
      if (response.statusCode != 200) {
        return statusError(response.statusCode);
      }
      data = jsonDecode(utf8.decode(response.bodyBytes));
      answerText = getAnswerText(data);
    }
    if (answerText == null) {
      return MatchResult('error', emptyReason(data));
    }

    Map answer;
    try {
      answer = jsonDecode(answerText) as Map;
    } catch (e) {
      debugPrint('Could not read Gemini answer. Raw text: $answerText');
      return MatchResult('error', 'Gemini replied in an unexpected format.');
    }

    var match = answer['match'].toString().toLowerCase().trim();
    if (match != 'yes' && match != 'partial' && match != 'no') {
      debugPrint('Unknown match value. Raw text: $answerText');
      return MatchResult('error', 'Gemini replied in an unexpected format.');
    }
    var reason = (answer['reason'] ?? '').toString();
    final summary = (answer['summary'] ?? '').toString().trim();

    var score = double.tryParse(answer['score'].toString())?.round();
    if (score == null) {
      if (match == 'yes') score = 90;
      if (match == 'partial') score = 60;
      if (match == 'no') score = 20;
    }
    score ??= 0;
    if (score < 0) score = 0;
    if (score > 100) score = 100;

    // if not in article, partial only
    final unsupported = (answer['unsupported'] ?? '').toString().trim();
    final lower = unsupported.toLowerCase();
    if (lower.isNotEmpty && !lower.startsWith('none') && score > 70) {
      score = 70;
      match = 'partial';
      // if no warning, make one
      if (!reason.startsWith('The headline can be misleading')) {
        reason = 'The headline can be misleading because the article does '
            'not directly state: $unsupported';
      }
    }

    return MatchResult(match, reason, score, summary);
  } on http.ClientException catch (e) {
    debugPrint('Network error: $e');
    return MatchResult(
      'error',
      'Could not reach Gemini. Check your internet and try again.',
    );
  } on TimeoutException {
    debugPrint('Gemini did not answer in 30 seconds.');
    return MatchResult(
      'error',
      'Gemini took too long to answer. Please try again.',
    );
  } catch (e) {
    debugPrint('Headline check failed: $e');
    return MatchResult('error', 'Something went wrong while checking: $e');
  }
}

MatchResult statusError(int statusCode) {
  if (statusCode == 429) {
    return MatchResult(
      'error',
      'Too many checks right now. Please wait a minute and try again.',
    );
  }
  if (statusCode == 408) {
    return MatchResult(
      'error',
      'Gemini took too long to answer. Please try again.',
    );
  }
  if (statusCode == 503) {
    return MatchResult(
      'error',
      'Gemini is busy right now. Please try again in a few minutes.',
    );
  }
  return MatchResult(
    'error',
    'Could not check the headline (error $statusCode).',
  );
}

// get just the text from reply
String? getAnswerText(dynamic data) {
  if (data is! Map) return null;

  final candidates = data['candidates'];
  if (candidates is! List || candidates.isEmpty) return null;

  final content = candidates[0]['content'];
  if (content is! Map) return null;

  final parts = content['parts'];
  if (parts is! List || parts.isEmpty) return null;

  final text = parts[0]['text'];
  if (text is! String || text.trim().isEmpty) return null;

  return text;
}

String emptyReason(dynamic data) {
  if (data is Map) {
    final feedback = data['promptFeedback'];
    if (feedback is Map && feedback['blockReason'] != null) {
      return 'Gemini blocked this response (${feedback['blockReason']}).';
    }

    final candidates = data['candidates'];
    if (candidates is List && candidates.isNotEmpty) {
      final finishReason = candidates[0]['finishReason'];
      if (finishReason != null && finishReason != 'STOP') {
        return 'Gemini blocked this response ($finishReason).';
      }
    }
  }
  return 'Gemini returned an empty response.';
}


Future<http.Response> sendToGemini(String model, String prompt) async {
  final url = 'https://generativelanguage.googleapis.com/v1beta/'
      'models/$model:generateContent';

  final response = await http
      .post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'x-goog-api-key': geminiKey,
        },
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt},
              ],
            },
          ],
          'generationConfig': {
            'temperature': 0,
            'responseMimeType': 'application/json',
          },
        }),
      )
      .timeout(
        const Duration(seconds: 15),
        // if too slow, try next
        onTimeout: () => http.Response('', 408),
      );

  debugPrint('Gemini ($model) status: ${response.statusCode}');
  debugPrint('Gemini ($model) body: ${response.body}');

  return response;
}
