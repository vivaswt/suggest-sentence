import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:deep_pick/deep_pick.dart';

extension type JSONString(String value) {}

Future<List<String>> generateSentences(
  String mainWord,
  List<String> subWords,
) => _fetchSentencesFromGemini(mainWord, subWords).then(_parseSentences);

Future<JSONString> _fetchSentencesFromGemini(
  String mainWord,
  List<String> subWords,
) async {
  const String url =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-3-flash-preview:generateContent';

  final Map<String, String> headers = {
    'x-goog-api-key': Platform.environment['GEMINI_API_KEY'] ?? '',
    'Content-Type': 'application/json',
  };

  final subWordsString = subWords.map((w) => '"$w"').join(',');
  final prompt = _generateSentencesPrompt
      .replaceFirst('@mainWord', mainWord)
      .replaceFirst('@subWords', subWordsString);

  final body = {
    "contents": [
      {
        "parts": [
          {"text": prompt},
        ],
      },
    ],
    "generationConfig": {
      "responseMimeType": "application/json",
      "responseSchema": {
        "type": "OBJECT",
        "properties": {
          "sentences": {
            "type": "ARRAY",
            "items": {"type": "STRING"},
          },
        },
      },
    },
  };

  final res = await http.post(
    Uri.parse(url),
    headers: headers,
    body: jsonEncode(body),
  );

  if (res.statusCode == 200) {
    return JSONString(res.body);
  } else {
    throw Exception(
      'Failded to generate sentences. Status Code = ${res.statusCode}, Message = ${res.body}',
    );
  }
}

const String _generateSentencesPrompt = '''
  Show me five example English sentences for English learners following the next conditions:
  * The main target word is "@mainWord".
  * The sentence should contain the main target word and one of the sub target words @subWords.
  * The length of sentence is under 15 words.
  * Assume that the level of the learners is B2.
  * Show the top 5 that have more natural context to describe.
''';

List<String> _parseSentences(JSONString jsonString) {
  final json = jsonDecode(jsonString.value);
  final response = pick(json);
  final String? resultJSONString = response(
    'candidates',
    0,
    'content',
    'parts',
    0,
    'text',
  ).asStringOrNull();
  final String? blockReason = response(
    'promptFeedback',
    'blockReason',
  ).asStringOrNull();

  if (resultJSONString == null) {
    throw Exception('Fail to parse sentences - reason: $blockReason');
  }

  final resultJson = jsonDecode(resultJSONString);

  return pick(
    resultJson,
    'sentences',
  ).asListOrThrow((p) => p.asString()).toList();
}
