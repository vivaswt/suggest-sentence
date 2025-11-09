import 'package:flutter/material.dart';
import 'package:suggest_sentence/screen/word_selection.dart';

class FirstScreen extends StatelessWidget {
  const FirstScreen({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      appBar: AppBar(
        title: Row(
          spacing: 8,
          children: [Icon(Icons.calendar_month), const Text('Date Selection')],
        ),
      ),
      body: DateSelection(),
    ),
    title: 'playground',
    theme: ThemeData(
      colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.amber),
      appBarTheme: AppBarTheme(
        iconTheme: IconThemeData(color: Colors.amber),
        actionsIconTheme: IconThemeData(color: Colors.amber),
      ),
      iconTheme: IconThemeData(color: Colors.amber),
      hoverColor: Colors.amber.withAlpha(20),
      highlightColor: Colors.amber.withAlpha(30),
      splashColor: Colors.amber.withAlpha(60),
      visualDensity: VisualDensity.adaptivePlatformDensity,
    ),
  );
}

class DateSelection extends StatefulWidget {
  const DateSelection({super.key});

  @override
  State<DateSelection> createState() => _DateSelectionState();
}

class _DateSelectionState extends State<DateSelection> {
  DateTime selectedDate = DateTime.now().add(Duration(days: -1));

  @override
  Widget build(BuildContext context) {
    return Center(
      child: IntrinsicWidth(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: Text('Base Date:'),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(_formatAsDateOnly(selectedDate)),
                ),
                IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () => _selectDate(context),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) =>
                        WordSelectionScreen(selectedDate: selectedDate),
                  ),
                );
              },
              child: const Text('Select'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final last = DateTime.now();
    final first = last.add(Duration(days: -7));
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: first,
      lastDate: last,
    );
    if (pickedDate != null && pickedDate != selectedDate) {
      setState(() {
        selectedDate = pickedDate;
      });
    }
  }

  String _formatAsDateOnly(DateTime date) =>
      date.toLocal().toString().split(' ')[0];
}
