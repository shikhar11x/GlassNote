import 'package:material_ui/material_ui.dart';

import '../home/home_screen.dart' show DashCard;
import 'cards_controller.dart';

class CardsScreen extends StatefulWidget {
  const CardsScreen({super.key, required this.controller});
  final CardsController controller;

  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  List<FlashCard> _queue = [];
  bool _showAnswer = false;

  CardsController get _c => widget.controller;

  void _start(Iterable<FlashCard> cards) => setState(() {
    _queue = cards.toList()..shuffle();
    _showAnswer = false;
  });

  void _grade(Grade grade) {
    final card = _queue.removeAt(0);
    _c.grade(card, grade);
    setState(() {
      if (grade == Grade.again) _queue.add(card);
      _showAnswer = false;
    });
  }

  /// Returns the typed values, or null if cancelled or left empty.
  Future<List<String>?> _ask(String title, List<String> labels) {
    final values = List.filled(labels.length, '');
    return showDialog<List<String>>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < labels.length; i++)
              TextField(
                autofocus: i == 0,
                minLines: 1,
                maxLines: 4,
                decoration: InputDecoration(labelText: labels[i]),
                onChanged: (v) => values[i] = v.trim(),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (values.every((v) => v.isNotEmpty)) {
                Navigator.pop(context, values);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _addDeck() async {
    final v = await _ask('New deck', ['Subject name']);
    if (v != null) _c.update(() => _c.decks.add(Deck(v[0])));
  }

  Future<void> _addCard(Deck deck) async {
    final v = await _ask('New card', ['Question', 'Answer']);
    if (v != null) _c.update(() => deck.cards.add(FlashCard(v[0], v[1])));
  }

  void _delete<T>(List<T> list, T item, String message) {
    final index = list.indexOf(item);
    _c.update(() => list.removeAt(index));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        persist: false,
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () =>
              _c.update(() => list.insert(index.clamp(0, list.length), item)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _c,
      builder: (context, _) => _queue.isEmpty ? _decks() : _review(),
    );
  }

  Widget _review() {
    final card = _queue.first;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('${_queue.length} left', textAlign: TextAlign.center),
        const SizedBox(height: 12),
        DashCard(
          width: double.infinity,
          title: _showAnswer ? 'Answer' : 'Question',
          action: IconButton(
            tooltip: 'Mark difficult',
            icon: Icon(card.difficult ? Icons.star : Icons.star_border),
            onPressed: () => _c.update(() => card.difficult = !card.difficult),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 160),
            child: Center(
              child: Text(
                _showAnswer ? card.answer : card.question,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            if (!_showAnswer)
              FilledButton(
                onPressed: () => setState(() => _showAnswer = true),
                child: const Text('Show answer'),
              )
            else ...[
              OutlinedButton(
                onPressed: () => _grade(Grade.again),
                child: const Text('Again'),
              ),
              OutlinedButton(
                onPressed: () => _grade(Grade.hard),
                child: const Text('Hard'),
              ),
              FilledButton(
                onPressed: () => _grade(Grade.good),
                child: const Text('Good'),
              ),
            ],
            TextButton(onPressed: () => _start([]), child: const Text('Stop')),
          ],
        ),
      ],
    );
  }

  Widget _decks() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (_c.decks.isEmpty)
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Add a deck for your first subject',
              textAlign: TextAlign.center,
            ),
          ),
        for (final deck in _c.decks)
          Padding(
            key: ObjectKey(deck),
            padding: const EdgeInsets.only(bottom: 12),
            child: _deck(deck),
          ),
        FilledButton.icon(
          onPressed: _addDeck,
          icon: const Icon(Icons.add),
          label: const Text('Add deck'),
        ),
      ],
    );
  }

  Widget _deck(Deck deck) {
    final difficult = deck.cards.where((c) => c.difficult).toList();
    return DashCard(
      width: double.infinity,
      title: deck.name,
      action: IconButton(
        tooltip: 'Delete deck',
        icon: const Icon(Icons.delete_outline, size: 18),
        onPressed: () => _delete(_c.decks, deck, 'Deck deleted'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${deck.cards.length} cards, ${deck.dueCount} due today'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed: deck.dueCount == 0
                    ? null
                    : () => _start(deck.cards.where((c) => c.isDue)),
                child: const Text('Revise'),
              ),
              OutlinedButton(
                onPressed: difficult.isEmpty ? null : () => _start(difficult),
                child: Text('Difficult (${difficult.length})'),
              ),
              OutlinedButton(
                onPressed: () => _addCard(deck),
                child: const Text('Add card'),
              ),
            ],
          ),
          if (deck.cards.isNotEmpty)
            ExpansionTile(
              title: const Text('All cards'),
              children: [
                for (final card in deck.cards)
                  ListTile(
                    dense: true,
                    title: Text(card.question),
                    subtitle: Text(card.answer),
                    trailing: IconButton(
                      tooltip: 'Delete card',
                      icon: const Icon(Icons.close, size: 16),
                      onPressed: () =>
                          _delete(deck.cards, card, 'Card deleted'),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
