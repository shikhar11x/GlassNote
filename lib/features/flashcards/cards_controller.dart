import 'dart:async';

import 'package:flutter/foundation.dart';

import '../habits/habits_controller.dart' show dayKey;

enum Grade { again, hard, good }

class FlashCard {
  FlashCard(
    this.question,
    this.answer, {
    this.box = 0,
    this.difficult = false,
    DateTime? due,
  }) : due = due ?? DateTime.now();

  final String question, answer;
  int box;
  bool difficult;
  DateTime due;

  bool get isDue => dayKey(due).compareTo(dayKey(DateTime.now())) <= 0;

  Map<String, dynamic> toJson() => {
    'q': question,
    'a': answer,
    'box': box,
    'difficult': difficult,
    'due': due.toIso8601String(),
  };

  factory FlashCard.fromJson(Map<String, dynamic> j) => FlashCard(
    j['q'] as String,
    j['a'] as String,
    box: j['box'] as int,
    difficult: j['difficult'] as bool,
    due: DateTime.parse(j['due'] as String),
  );
}

class Deck {
  Deck(this.name, [List<FlashCard>? cards]) : cards = cards ?? [];

  final String name;
  final List<FlashCard> cards;

  int get dueCount => cards.where((c) => c.isDue).length;

  Map<String, dynamic> toJson() => {
    'name': name,
    'cards': [for (final c in cards) c.toJson()],
  };

  factory Deck.fromJson(Map<String, dynamic> j) => Deck(j['name'] as String, [
    for (final c in j['cards'] as List)
      FlashCard.fromJson(c as Map<String, dynamic>),
  ]);
}

class CardsController extends ChangeNotifier {
  CardsController(List<Deck> initial) : decks = [...initial] {
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => _check());
  }

  static const _days = [0, 1, 3, 7, 14, 30];

  final List<Deck> decks;
  void Function(String message)? onReminder;
  late final Timer _timer;
  String? _remindedOn;

  void update([VoidCallback? change]) {
    change?.call();
    notifyListeners();
  }

  void grade(FlashCard card, Grade grade) => update(() {
    card.box = switch (grade) {
      Grade.again => 0,
      Grade.hard => 1,
      Grade.good => (card.box + 1).clamp(1, _days.length - 1),
    };
    if (grade != Grade.good) card.difficult = true;
    final now = DateTime.now();
    card.due = DateTime(now.year, now.month, now.day + _days[card.box]);
  });

  // At most one reminder a day, and not early in the morning.
  void _check() {
    final now = DateTime.now();
    final due = decks.fold(0, (sum, d) => sum + d.dueCount);
    if (now.hour < 9 || due == 0 || _remindedOn == dayKey(now)) return;
    _remindedOn = dayKey(now);
    notifyListeners();
    onReminder?.call('$due flashcards are ready to revise.');
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }
}
