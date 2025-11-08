import 'package:flutter/material.dart';

void main() => runApp(const FlashcardApp());

class FlashcardApp extends StatelessWidget {
  const FlashcardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mini Flashcards',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const FlashcardHome(),
    );
  }
}

class Flashcard {
  String question;
  String answer;
  bool revealed;

  Flashcard({required this.question, required this.answer, this.revealed = false});
}

class FlashcardHome extends StatefulWidget {
  const FlashcardHome({super.key});

  @override
  State<FlashcardHome> createState() => _FlashcardHomeState();
}

class _FlashcardHomeState extends State<FlashcardHome> {
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();

  final List<Flashcard> _items = [
    Flashcard(question: 'What is Flutter?', answer: 'An open-source UI toolkit by Google.'),
    Flashcard(question: 'Stateful or Stateless?', answer: 'Use StatefulWidget for mutable state.'),
    Flashcard(question: 'Dart language?', answer: 'A programming language optimized for UI.'),
    Flashcard(question: 'What is a Widget?', answer: 'A description of part of a UI.'),
    Flashcard(question: 'What is setState?', answer: 'A method to schedule widget rebuilds.'),
  ];

  int _learnedCount = 0;
  late final List<Flashcard> _original;

  @override
  void initState() {
    super.initState();
    _original = _items.map((e) => Flashcard(question: e.question, answer: e.answer)).toList();
  }

  Future<void> _refresh() async {
    await Future.delayed(const Duration(milliseconds: 700));

    final currentCount = _items.length;
    for (var i = currentCount - 1; i >= 0; i--) {
      _removeAt(i, animate: true, markLearned: false);
    }

    await Future.delayed(const Duration(milliseconds: 120));

    for (var i = 0; i < _original.length; i++) {
      final newCard = Flashcard(question: _original[i].question, answer: _original[i].answer);
      _items.insert(i, newCard);
      _listKey.currentState?.insertItem(i, duration: const Duration(milliseconds: 350));
    }

    setState(() {
      _learnedCount = 0;
    });
  }

  void _removeAt(int index, {bool animate = true, bool markLearned = true}) {
    final removedItem = _items.removeAt(index);
    if (markLearned) _learnedCount++;

    if (animate) {
      _listKey.currentState?.removeItem(
        index,
            (context, animation) => _buildCard(removedItem, animation, removed: true),
        duration: const Duration(milliseconds: 350),
      );
    } else {
      setState(() {});
    }

    setState(() {});
  }

  Widget _buildCard(Flashcard card, Animation<double> animation, {bool removed = false, int? index}) {
    return SizeTransition(
      sizeFactor: animation,
      axis: Axis.vertical,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Dismissible(
          key: ValueKey(card.question + (card.revealed ? 'r' : '')),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(color: Colors.green.shade600, borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.check, color: Colors.white),
          ),
          onDismissed: (_) {
            final idx = index ?? _items.indexWhere((e) => e.question == card.question);
            if (idx >= 0 && idx < _items.length) {
              _removeAt(idx, animate: true, markLearned: true);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Marked learned: "${card.question}"')));
            }
          },
          child: Card(
            elevation: 2,
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () {
                setState(() {
                  card.revealed = !card.revealed;
                });
              },
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(card.question, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    AnimatedCrossFade(
                      firstChild: const SizedBox.shrink(),
                      secondChild: Text(card.answer, style: const TextStyle(fontSize: 14)),
                      crossFadeState: card.revealed ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                      duration: const Duration(milliseconds: 300),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Icon(card.revealed ? Icons.visibility : Icons.visibility_off, size: 18, color: Colors.grey[600]),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _addNewCard() {
    final newCard = Flashcard(
      question: 'New question ${DateTime.now().millisecondsSinceEpoch % 1000}?',
      answer: 'This is the dynamically added answer.',
    );
    final insertIndex = 0;
    _items.insert(insertIndex, newCard);
    _listKey.currentState?.insertItem(insertIndex, duration: const Duration(milliseconds: 350));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final total = _items.length + _learnedCount;
    return Scaffold(
      backgroundColor: Colors.blue.shade50, // Added background color
      floatingActionButton: FloatingActionButton(
        onPressed: _addNewCard,
        child: const Icon(Icons.add),
        tooltip: 'Add new question',
      ),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              pinned: true,
              expandedHeight: 120,
              backgroundColor: Colors.blue,
              flexibleSpace: FlexibleSpaceBar(
                title: Text('Flashcards — $_learnedCount of $total learned'),
                background: Container(
                  alignment: Alignment.bottomLeft,
                  padding: const EdgeInsets.all(16),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : _learnedCount / total,
                    backgroundColor: Colors.white24,
                    color: Colors.lightGreenAccent,
                  ),
                ),
              ),
            ),
          ];
        },
        body: RefreshIndicator(
          onRefresh: _refresh,
          child: AnimatedList(
            key: _listKey,
            initialItemCount: _items.length,
            physics: const AlwaysScrollableScrollPhysics(),
            itemBuilder: (context, index, animation) {
              final card = _items[index];
              return _buildCard(card, animation, index: index);
            },
          ),
        ),
      ),
    );
  }
}
