import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:suggest_sentence/api/gemini.dart';

class SentenceScreen extends StatelessWidget {
  final String mainWord;
  final List<String> subWords;

  const SentenceScreen({
    super.key,
    required this.mainWord,
    required this.subWords,
  });

  @override
  Widget build(BuildContext context) {
    final future = generateSentences(mainWord, subWords);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          spacing: 8,
          children: [Icon(Icons.article), const Text('Generated Sentences')],
        ),
      ),
      body: FutureBuilder<List<String>>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('${snapshot.error}'));
          }
          if (snapshot.hasData) {
            final sentences = snapshot.data!;
            if (sentences.isEmpty) {
              return const Center(child: Text('No sentences found.'));
            }
            return SentenceList(sentences: sentences);
          }
          return const Center(child: Text('No sentences generated.'));
        },
      ),
    );
  }
}

class SentenceList extends StatelessWidget {
  final List<String> sentences;

  const SentenceList({super.key, required this.sentences});

  @override
  Widget build(BuildContext context) =>
      ListView.builder(itemCount: sentences.length, itemBuilder: _itemBuilder);

  Widget _itemBuilder(BuildContext context, int index) {
    final sentence = sentences[index];
    return ListTile(
      hoverColor: Theme.of(context).hoverColor,
      title: Text(sentence),
      trailing: IconButton(
        onPressed: () => _copySentence(sentence),
        icon: Icon(Icons.content_copy),
      ),
      onTap: () => _copySentence(sentence),
    );
  }

  void _copySentence(String sentence) =>
      Clipboard.setData(ClipboardData(text: sentence));
}
