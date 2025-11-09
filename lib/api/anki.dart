import 'dart:convert';

import 'package:http/http.dart' as http;

//typedef CardId = int;
extension type CardId(int value) {}

class CardInfo {
  final CardId cardId;
  final String text;
  final String meaning;
  final int interval;

  CardInfo({
    required this.cardId,
    required this.text,
    required this.meaning,
    required this.interval,
  });

  @override
  String toString() =>
      'CardInfo(cardId: $cardId, text: $text, meaning: $meaning, interval: $interval)';
}

const ankiUrl = 'http://localhost:8765';

Future<List<CardId>> findCards(String query) async {
  final body = {
    'action': 'findCards',
    'version': 6,
    'params': {'query': query},
  };

  final response = http.post(Uri.parse(ankiUrl), body: jsonEncode(body));

  return response.then((r) => r.body).then(jsonDecode).then(parseCards);
}

List<CardId> parseCards(dynamic json) => switch (json) {
  {'result': final List<dynamic> result, 'error': null}
      when result.every((e) => e is CardId) =>
    result.cast<CardId>(),
  {'error': final String error} => throw Exception(error),
  _ => throw const FormatException('Unknown or invalid AnkiConnect response'),
};

Future<List<CardInfo>> getCardsInfo(Iterable<CardId> cardIds) async {
  final body = {
    'action': 'cardsInfo',
    'version': 6,
    'params': {'cards': cardIds},
  };

  final response = http.post(Uri.parse(ankiUrl), body: jsonEncode(body));

  return response.then((r) => r.body).then(jsonDecode).then(parseCardsInfo);
}

List<CardInfo> parseCardsInfo(dynamic json) => switch (json) {
  {'result': final List<dynamic> result, 'error': null} =>
    result.map(parseCardInfo).nonNulls.toList(),
  {'error': final String error} => throw Exception(error),
  _ => throw const FormatException('Unknown or invalid AnkiConnect response'),
};

CardInfo? parseCardInfo(dynamic json) => switch (json) {
  // Case: 'Basic' note type
  {
    'cardId': final int cardId,
    'fields': {
      'Front': {'value': final String text},
      'Meaning': {'value': final String meaning},
      'Back': {'value': final String back},
    },
    'modelName': 'Basic',
    'interval': final int interval,
  } =>
    CardInfo(
      cardId: CardId(cardId),
      text: text,
      meaning: meaning.isEmpty ? back : meaning,
      interval: interval,
    ),

  // Other note types
  {'modelName': _} => null,

  // Invalid Info
  _ => throw FormatException('Invalid card info'),
};

Future<List<CardInfo>> getYesterdayMistakenCards() async =>
    findCards('rated:2:1 -rated:1:1').then(getCardsInfo);

Future<List<CardInfo>> getMistakenCardsByDay(DateTime day) {
  final daysDiff = DateTime.now().difference(day).inDays;
  final query = 'rated:${daysDiff + 1}:1 -rated:$daysDiff:1';
  return findCards(query).then(getCardsInfo);
}
