import 'package:material_ui/material_ui.dart';

import '../models/flashcard_models.dart';
import '../theme/app_colors.dart';
import '../widgets/placeholder_screen.dart';
import 'decks_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  // 0: Главная
  // 1: Темы
  // 2: Повторение
  // 3: Профиль
  int _currentIndex = 1;

  final List<Deck> _decks = [];
  final List<Flashcard> _cards = [];

  void _addDeck(Deck deck) {
    setState(() => _decks.insert(0, deck));
  }

  void _toggleDeckFavorite(String deckId) {
    setState(() {
      final idx = _decks.indexWhere((d) => d.id == deckId);
      if (idx != -1) {
        _decks[idx] = _decks[idx].copyWith(isFavorite: !_decks[idx].isFavorite);
      }
    });
  }

  void _deleteDeck(String deckId) {
    setState(() {
      _decks.removeWhere((d) => d.id == deckId);
      _cards.removeWhere((c) => c.deckId == deckId);
    });
  }

  void _syncDeckCardCount(String deckId) {
    final count = _cards.where((c) => c.deckId == deckId).length;
    final idx = _decks.indexWhere((d) => d.id == deckId);
    if (idx != -1) {
      final current = _decks[idx];
      _decks[idx] = current.copyWith(
        totalCards: count,
        learnedCards: current.learnedCards.clamp(0, count),
      );
    }
  }

  void _addCard(Flashcard card) {
    setState(() {
      _cards.insert(0, card);
      _syncDeckCardCount(card.deckId);
    });
  }

  void _updateCard(Flashcard updated) {
    setState(() {
      final idx = _cards.indexWhere((c) => c.id == updated.id);
      if (idx != -1) _cards[idx] = updated;
    });
  }

  void _deleteCard(String cardId, String deckId) {
    setState(() {
      _cards.removeWhere((c) => c.id == cardId);
      _syncDeckCardCount(deckId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const PlaceholderScreen(title: 'Главная'),
      DecksScreen(
        decks: _decks,
        cards: _cards,
        onAddDeck: _addDeck,
        onToggleDeckFavorite: _toggleDeckFavorite,
        onDeleteDeck: _deleteDeck,
        onAddCard: _addCard,
        onUpdateCard: _updateCard,
        onDeleteCard: _deleteCard,
      ),
      const PlaceholderScreen(title: 'Повторение'),
      const PlaceholderScreen(title: 'Профиль'),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
              children: [
                Expanded(
                  child: _NavItem(
                    icon: Icons.home_rounded,
                    label: 'Главная',
                    selected: _currentIndex == 0,
                    onTap: () => setState(() => _currentIndex = 0),
                  ),
                ),
                Expanded(
                  child: _NavItem(
                    icon: Icons.grid_view_rounded,
                    label: 'Темы',
                    selected: _currentIndex == 1,
                    onTap: () => setState(() => _currentIndex = 1),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: GestureDetector(
                      onTap: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const PlaceholderScreen(
                              title: 'Создание и редактирование карточки',
                            ),
                          ),
                        );
                      },
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _NavItem(
                    icon: Icons.history_rounded,
                    label: 'Повторение',
                    selected: _currentIndex == 2,
                    onTap: () => setState(() => _currentIndex = 2),
                  ),
                ),
                Expanded(
                  child: _NavItem(
                    icon: Icons.person_outline_rounded,
                    label: 'Профиль',
                    selected: _currentIndex == 3,
                    onTap: () => setState(() => _currentIndex = 3),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textSecondary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
