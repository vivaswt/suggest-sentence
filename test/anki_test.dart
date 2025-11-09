import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:suggest_sentence/api/anki.dart';

void main() {
  group('anki find cards', () {
    test('should return ids of cards', () async {
      final result = await findCards('rated:2:1 -rated:1:1');
      expect(result, isNotEmpty);
    });
  });

  group('anki parse cards info', () {
    test('parseCardsInfo should correctly parse a valid response', () {
      // Assumes json/cards.json contains a list of valid "Basic" cards.
      final file = File('json/cards.json').readAsStringSync();
      final json = jsonDecode(file);
      final cards = parseCardsInfo(json);

      expect(cards, isA<List<CardInfo>>());
      expect(cards.length, 2);

      expect(cards[0].cardId, 1619247212393);
      expect(cards[0].text, 'nest');
      expect(cards[0].meaning, '巣');
      expect(cards[0].interval, 21);

      expect(cards[1].cardId, 1619247212412);
      expect(cards[1].text, 'to make a nest');
      expect(cards[1].meaning, '巣を作る');
      expect(cards[1].interval, 21);
    });

    test(
      'parseCardsInfo should filter out non-Basic cards from the response',
      () {
        // Assumes json/cards2.json contains one "Basic" and one "Cloze" card.
        final file = File('json/cards2.json').readAsStringSync();
        final json = jsonDecode(file);
        final cards = parseCardsInfo(json);

        // The parser should only return the "Basic" card.
        expect(cards.length, 1);
        expect(cards.first.cardId, 1619247212393);
      },
    );

    test('parseCardsInfo should throw an exception on API error', () {
      final json = {'result': null, 'error': 'Anki is not running'};
      expect(() => parseCardsInfo(json), throwsException);
    });

    test('parseCardsInfo should throw FormatException on invalid response', () {
      final json = {'foo': 'bar'};
      expect(() => parseCardsInfo(json), throwsA(isA<FormatException>()));
    });
  });

  group('anki parse card info', () {
    test('should parse a valid Basic card', () {
      final json = {
        'cardId': 123,
        'fields': {
          'Front': {'value': 'Hello'},
          'Meaning': {'value': 'こんにちは'},
          'Back': {'value': 'こんにちは Back'},
        },
        'modelName': 'Basic',
        'interval': 10,
      };

      final cardInfo = parseCardInfo(json);
      expect(cardInfo, isNotNull);
      expect(cardInfo!.cardId, 123);
      expect(cardInfo.text, 'Hello');
      expect(cardInfo.meaning, 'こんにちは');
      expect(cardInfo.interval, 10);
    });

    test('should return null for non-Basic cards', () {
      final json = {
        'cardId': 456,
        'modelName': 'Cloze',
        'fields': {},
        'interval': 5,
      };
      final cardInfo = parseCardInfo(json);
      expect(cardInfo, isNull);
    });

    test('should throw FormatException for invalid card structure', () {
      // This JSON is invalid because it's missing the 'modelName' field.
      final json = {'cardId': 789, 'fields': {}};
      expect(() => parseCardInfo(json), throwsA(isA<FormatException>()));
    });
  });

  group('getYesterdayMistakenCards', () {
    test('nomal test', () async {
      final result = await getYesterdayMistakenCards();
      expect(result, isNotEmpty);
      result.forEach(print);
    });
  });
}
