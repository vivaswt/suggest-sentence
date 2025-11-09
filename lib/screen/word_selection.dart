import 'package:flutter/material.dart';
import 'package:suggest_sentence/api/anki.dart';
import 'package:suggest_sentence/screen/sentence.dart';

class WordSelectionScreen extends StatefulWidget {
  final DateTime selectedDate;
  const WordSelectionScreen({super.key, required this.selectedDate});

  @override
  State<WordSelectionScreen> createState() => _WordSelectionScreenState();
}

class _WordSelectionScreenState extends State<WordSelectionScreen> {
  late final Future<List<CardInfo>> _cards;
  String _mainWord = "";
  List<String> _subWords = [];

  @override
  void initState() {
    super.initState();
    _cards = getMistakenCardsByDay(widget.selectedDate);
  }

  void changeMainWord(String word) {
    setState(() {
      _mainWord = word;
    });
  }

  void selectSubWord(String word) {
    setState(() {
      _subWords.add(word);
    });
  }

  void deselectSubWord(String word) {
    setState(() {
      _subWords.remove(word);
    });
  }

  bool canGenerate() => _mainWord.isNotEmpty && _subWords.isNotEmpty;

  void generateSentences() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) =>
            SentenceScreen(mainWord: _mainWord, subWords: _subWords),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          spacing: 8,
          children: [Icon(Icons.text_fields), const Text('Word Selection')],
        ),
      ),
      body: FutureBuilder<List<CardInfo>>(
        future: _cards,
        builder:
            (BuildContext context, AsyncSnapshot<List<CardInfo>> snapshot) {
              if (snapshot.hasData) {
                final cards = snapshot.data!;
                final words = cards.map((wi) => wi.text).toList();

                if (words.isEmpty) {
                  return const Center(child: Text('No cards found.'));
                }

                if (_mainWord.isEmpty) {
                  _mainWord = cards.first.text;
                  _subWords = [...words];
                }

                return SizedBox(
                  //width: 600,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: MainWordChoice(
                              words: words,
                              mainWord: _mainWord,
                              changeMainWord: changeMainWord,
                            ),
                          ),
                          Expanded(
                            child: SubWordsChoice(
                              words: words,
                              subWords: _subWords,
                              selectSubWord: selectSubWord,
                              deselectSubWord: deselectSubWord,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: ElevatedButton(
                            onPressed: canGenerate() ? generateSentences : null,
                            child: Text('Generate Sentences'),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              } else if (snapshot.hasError) {
                return Text('${snapshot.error}');
              } else {
                return const CircularProgressIndicator();
              }
            },
      ),
    );
  }
}

class MainWordChoice extends StatelessWidget {
  final List<String> words;
  final String mainWord;
  final void Function(String) changeMainWord;

  const MainWordChoice({
    super.key,
    required this.words,
    required this.mainWord,
    required this.changeMainWord,
  });

  @override
  Widget build(BuildContext context) {
    final radios = words
        .map((w) => RadioListTile(value: w, title: Text(w)))
        .toList();
    return Column(
      children: [
        const Text('Main Word'),
        const SizedBox(height: 8),
        RadioGroup<String>(
          groupValue: mainWord,
          onChanged: (v) => changeMainWord(v!),
          child: Column(children: radios),
        ),
      ],
    );
  }
}

class SubWordsChoice extends StatelessWidget {
  final List<String> words;
  final List<String> subWords;
  final void Function(String) selectSubWord;
  final void Function(String) deselectSubWord;

  const SubWordsChoice({
    super.key,
    required this.words,
    required this.subWords,
    required this.selectSubWord,
    required this.deselectSubWord,
  });

  @override
  Widget build(BuildContext context) {
    final checkBoxes = words
        .map(
          (w) => CheckboxListTile(
            value: subWords.contains(w),
            title: Text(w),
            onChanged: (newValue) =>
                newValue! ? selectSubWord(w) : deselectSubWord(w),
          ),
        )
        .toList();
    return Column(
      children: [
        const Text('Sub Words'),
        const SizedBox(height: 8),
        ...checkBoxes,
      ],
    );
  }
}
