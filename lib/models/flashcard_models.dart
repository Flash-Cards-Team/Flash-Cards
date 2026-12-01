import 'package:material_ui/material_ui.dart';

enum CardDifficulty { easy, medium, hard }

class Deck {
  final String id;
  final String name;
  final bool isFavorite;
  final IconData icon;

  const Deck({
    required this.id,
    required this.name,
    this.isFavorite = false,
    this.icon = Icons.style_outlined,
  });

  Deck copyWith({
    String? id,
    String? name,
    bool? isFavorite,
    IconData? icon,
  }) {
    return Deck(
      id: id ?? this.id,
      name: name ?? this.name,
      isFavorite: isFavorite ?? this.isFavorite,
      icon: icon ?? this.icon,
    );
  }
}

class Flashcard {
  final String id;
  final String? deckId; // null — отдельная карточка в корне менеджера
  final String question;
  final String answer;
  final bool isFavorite;
  final CardDifficulty difficulty;

  const Flashcard({
    required this.id,
    this.deckId,
    required this.question,
    required this.answer,
    this.isFavorite = false,
    this.difficulty = CardDifficulty.medium,
  });

  Flashcard copyWith({
    String? id,
    String? deckId,
    bool clearDeck = false,
    String? question,
    String? answer,
    bool? isFavorite,
    CardDifficulty? difficulty,
  }) {
    return Flashcard(
      id: id ?? this.id,
      deckId: clearDeck ? null : (deckId ?? this.deckId),
      question: question ?? this.question,
      answer: answer ?? this.answer,
      isFavorite: isFavorite ?? this.isFavorite,
      difficulty: difficulty ?? this.difficulty,
    );
  }
}
