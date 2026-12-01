import 'package:material_ui/material_ui.dart';
import '../models/flashcard_models.dart';
import '../theme/app_colors.dart';
import 'cards_screen.dart';

enum _DeckFilter { all, favorites, recent }

class DecksScreen extends StatefulWidget {
  final List<Deck> decks;
  final List<Flashcard> cards;
  final ValueChanged<Deck> onAddDeck;
  final ValueChanged<String> onToggleDeckFavorite;
  final ValueChanged<String> onDeleteDeck;
  final ValueChanged<Flashcard> onAddCard;
  final ValueChanged<Flashcard> onUpdateCard;
  final void Function(String cardId, String deckId) onDeleteCard;

  const DecksScreen({
    super.key,
    required this.decks,
    required this.cards,
    required this.onAddDeck,
    required this.onToggleDeckFavorite,
    required this.onDeleteDeck,
    required this.onAddCard,
    required this.onUpdateCard,
    required this.onDeleteCard,
  });

  @override
  State<DecksScreen> createState() => _DecksScreenState();
}

class _DecksScreenState extends State<DecksScreen> {
  final TextEditingController _searchController = TextEditingController();
  _DeckFilter _filter = _DeckFilter.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Deck> get _filteredDecks {
    return widget.decks.where((deck) {
      final matchesFilter = switch (_filter) {
        _DeckFilter.all => true,
        _DeckFilter.favorites => deck.isFavorite,
        _DeckFilter.recent => deck.isRecent,
      };
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          deck.title.toLowerCase().contains(q) ||
          deck.subtitle.toLowerCase().contains(q);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  Future<void> _openCreateDeckDialog() async {
    final titleCtrl = TextEditingController();
    final subtitleCtrl = TextEditingController();

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Новая тема'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'Название (например, Алгебра)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: subtitleCtrl,
              decoration: const InputDecoration(hintText: 'Краткое описание'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () {
              if (titleCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx, true);
            },
            child: const Text('Создать'),
          ),
        ],
      ),
    );

    if (created == true && mounted) {
      widget.onAddDeck(
        Deck(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          title: titleCtrl.text.trim(),
          subtitle: subtitleCtrl.text.trim().isEmpty
              ? 'Пользовательская колода'
              : subtitleCtrl.text.trim(),
          totalCards: 0,
          learnedCards: 0,
          isRecent: true,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final decks = _filteredDecks;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Темы',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: _openCreateDeckDialog,
            icon: const Icon(Icons.add, size: 26),
            tooltip: 'Добавить тему',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _query = val),
              decoration: InputDecoration(
                hintText: 'Поиск по темам',
                prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _FilterChipButton(
                  label: 'Все',
                  selected: _filter == _DeckFilter.all,
                  onTap: () => setState(() => _filter = _DeckFilter.all),
                ),
                const SizedBox(width: 8),
                _FilterChipButton(
                  label: 'Избранные',
                  selected: _filter == _DeckFilter.favorites,
                  onTap: () => setState(() => _filter = _DeckFilter.favorites),
                ),
                const SizedBox(width: 8),
                _FilterChipButton(
                  label: 'Недавние',
                  selected: _filter == _DeckFilter.recent,
                  onTap: () => setState(() => _filter = _DeckFilter.recent),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Популярные темы',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: decks.isEmpty
                  ? const Center(
                      child: Text(
                        'Темы не найдены',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : ListView.separated(
                      itemCount: decks.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final deck = decks[index];
                        final deckCards =
                            widget.cards.where((c) => c.deckId == deck.id).toList();

                        return Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => CardsScreen(
                                    deck: deck,
                                    cards: deckCards,
                                    onAddCard: widget.onAddCard,
                                    onUpdateCard: widget.onUpdateCard,
                                    onDeleteCard: (cardId) =>
                                        widget.onDeleteCard(cardId, deck.id),
                                  ),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: AppColors.primarySoft,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(deck.icon, color: AppColors.primary),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          deck.title,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${deck.totalCards} карточек',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '${deck.progressPercent}%',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    icon: const Icon(Icons.more_vert, size: 20),
                                    onSelected: (value) {
                                      if (value == 'fav') {
                                        widget.onToggleDeckFavorite(deck.id);
                                      } else if (value == 'delete') {
                                        widget.onDeleteDeck(deck.id);
                                      }
                                    },
                                    itemBuilder: (_) => [
                                      PopupMenuItem(
                                        value: 'fav',
                                        child: Text(
                                          deck.isFavorite
                                              ? 'Убрать из избранного'
                                              : 'В избранное',
                                        ),
                                      ),
                                      const PopupMenuItem(
                                        value: 'delete',
                                        child: Text(
                                          'Удалить тему',
                                          style: TextStyle(color: AppColors.danger),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
