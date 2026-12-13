// Asks Gemini if the headline matches the article.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class MatchResult {
  final String match;
  final String reason;
  final int score;
  final String summary; // what the article actually says, in 2-3 sentences

  MatchResult(this.match, this.reason, [this.score = 0, this.summary = '']);
}

// flutter run --dart-define=GEMINI_KEY=our_key
const String geminiKey = String.fromEnvironment('GEMINI_KEY');

const String mainModel = 'gemini-3.8-flash';
const String backupModel = 'gemini-3.5-flash-lite';

Future<MatchResult> checkHeadline(String headline, String article) async {
  if (geminiKey.isEmpty) {
    return MatchResult(
      'error',
      'No Gemini key. Run the app with --dart-define=GEMINI_KEY=your_key',
    );
  }

  var shortArticle = article;
  if (shortArticle.length > 5000) {
    shortArticle = shortArticle.substring(0, 5000);
  }

  final prompt = '''
Compare this news headline with the article below.
Judge by meaning, not by exact words. The article may use different
words that mean the same thing.

Headline: $headline

Article:
$shortArticle

The score is how well the article supports the headline's claim,
judged by meaning, not by exact words. Use these ranges:
- "yes" = score 80 to 100
- "partial" = score 40 to 79
- "no" = score 0 to 39

Also write a short summary of what the article actually reports:
2 to 3 plain sentences with the main facts (who, what, when, where).
Only use what is in the article. Do not add outside facts or opinions.

Reply in JSON only:
{"match": "yes" or "partial" or "no", "score": a number from 0 to 100, "reason": "one sentence", "summary": "2 to 3 sentences"}
''';

  try {
    var response = await sendToGemini(mainModel, prompt);
    var usedBackup = false;

    // Retry on 429/503, then use backup model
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

    final match = answer['match'].toString().toLowerCase().trim();
    if (match != 'yes' && match != 'partial' && match != 'no') {
      debugPrint('Unknown match value. Raw text: $answerText');
      return MatchResult('error', 'Gemini replied in an unexpected format.');
    }
    final reason = (answer['reason'] ?? '').toString();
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
      .timeout(const Duration(seconds: 30));

  debugPrint('Gemini ($model) status: ${response.statusCode}');
  debugPrint('Gemini ($model) body: ${response.body}');

  return response;
}
