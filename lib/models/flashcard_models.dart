import 'package:material_ui/material_ui.dart';

enum CardDifficulty { easy, medium, hard }

class Deck {
  final String id;
  final String name;
  final String? parentId; // null — колода в корне менеджера
  final bool isFavorite;
  final IconData icon;

  const Deck({
    required this.id,
    required this.name,
    this.parentId,
    this.isFavorite = false,
    this.icon = Icons.style_outlined,
  });

  Deck copyWith({
    String? id,
    String? name,
    String? parentId,
    bool clearParent = false,
    bool? isFavorite,
    IconData? icon,
  }) {
    return Deck(
      id: id ?? this.id,
      name: name ?? this.name,
      parentId: clearParent ? null : (parentId ?? this.parentId),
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
  final String topic;
  final List<String> tags;
  final bool isFavorite;
  final CardDifficulty difficulty;

  const Flashcard({
    required this.id,
    this.deckId,
    required this.question,
    required this.answer,
    this.topic = '',
    this.tags = const [],
    this.isFavorite = false,
    this.difficulty = CardDifficulty.medium,
  });

  Flashcard copyWith({
    String? id,
    String? deckId,
    bool clearDeck = false,
    String? question,
    String? answer,
    String? topic,
    List<String>? tags,
    bool? isFavorite,
    CardDifficulty? difficulty,
  }) {
    return Flashcard(
      id: id ?? this.id,
      deckId: clearDeck ? null : (deckId ?? this.deckId),
      question: question ?? this.question,
      answer: answer ?? this.answer,
      topic: topic ?? this.topic,
      tags: tags ?? this.tags,
      isFavorite: isFavorite ?? this.isFavorite,
      difficulty: difficulty ?? this.difficulty,
    );
  }
}
