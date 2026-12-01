import 'package:material_ui/material_ui.dart';

enum CardDifficulty { easy, medium, hard }

class Flashcard {
  final String id;
  final String deckId;
  final String question;
  final String answer;
  final bool isFavorite;
  final CardDifficulty difficulty;

  const Flashcard({
    required this.id,
    required this.deckId,
    required this.question,
    required this.answer,
    this.isFavorite = false,
    this.difficulty = CardDifficulty.medium,
  });

  Flashcard copyWith({
    String? id,
    String? deckId,
    String? question,
    String? answer,
    bool? isFavorite,
    CardDifficulty? difficulty,
  }) {
    return Flashcard(
      id: id ?? this.id,
      deckId: deckId ?? this.deckId,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      isFavorite: isFavorite ?? this.isFavorite,
      difficulty: difficulty ?? this.difficulty,
    );
  }
}

class Deck {
  final String id;
  final String title;
  final String subtitle;
  final int totalCards;
  final int learnedCards;
  final bool isFavorite;
  final bool isRecent;
  final IconData icon;

  const Deck({
    required this.id,
    required this.title,
    required this.subtitle,
    this.totalCards = 0,
    this.learnedCards = 0,
    this.isFavorite = false,
    this.isRecent = false,
    this.icon = Icons.style_outlined,
  });

  int get progressPercent =>
      totalCards == 0 ? 0 : ((learnedCards / totalCards) * 100).round();

  Deck copyWith({
    String? id,
    String? title,
    String? subtitle,
    int? totalCards,
    int? learnedCards,
    bool? isFavorite,
    bool? isRecent,
    IconData? icon,
  }) {
    return Deck(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      totalCards: totalCards ?? this.totalCards,
      learnedCards: learnedCards ?? this.learnedCards,
      isFavorite: isFavorite ?? this.isFavorite,
      isRecent: isRecent ?? this.isRecent,
      icon: icon ?? this.icon,
    );
  }
}
