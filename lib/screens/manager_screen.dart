import 'package:material_ui/material_ui.dart';

import '../models/flashcard_models.dart';
import '../theme/app_colors.dart';
import 'main_shell.dart';
import 'review_screen.dart';

/// Общий ключ для доступа к состоянию экрана повторения (`ThesisScreen`).
/// Передайте его в конструктор `ThesisScreen(key: thesisScreenKey)` при сборке экрана.


enum _ManagerFilter { all, favorites }

class ManagerScreen extends StatefulWidget {
  final List<Deck> decks;
  final List<Flashcard> cards;
  final ValueChanged<Deck> onAddDeck;
  final ValueChanged<Deck> onUpdateDeck;
  final ValueChanged<String> onDeleteDeck;
  final ValueChanged<Flashcard> onUpdateCard;
  final ValueChanged<Deck>? onPlayDeck;

  const ManagerScreen({
    super.key,
    required this.decks,
    required this.cards,
    required this.onAddDeck,
    required this.onUpdateDeck,
    required this.onDeleteDeck,
    required this.onUpdateCard,
    this.onPlayDeck,
  });

  @override
  State<ManagerScreen> createState() => _ManagerScreenState();
}

class _ManagerScreenState extends State<ManagerScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _currentDeckId; // null — корень менеджера
  _ManagerFilter _filter = _ManagerFilter.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Deck? get _currentDeck {
    if (_currentDeckId == null) return null;
    for (final d in widget.decks) {
      if (d.id == _currentDeckId) return d;
    }
    return null;
  }

  List<Deck> get _visibleDecks {
    if (_currentDeckId != null) return const [];
    final q = _query.trim().toLowerCase();

    return widget.decks.where((deck) {
      final matchesFilter = _filter == _ManagerFilter.all || deck.isFavorite;
      final matchesQuery = q.isEmpty || deck.name.toLowerCase().contains(q);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  List<Flashcard> get _visibleCards {
    final q = _query.trim().toLowerCase();

    return widget.cards.where((card) {
      final matchesLocation = card.deckId == _currentDeckId;
      final matchesFilter = _filter == _ManagerFilter.all || card.isFavorite;
      final matchesQuery =
          q.isEmpty ||
              card.question.toLowerCase().contains(q) ||
              card.answer.toLowerCase().contains(q);
      return matchesLocation && matchesFilter && matchesQuery;
    }).toList();
  }

  void _handlePlayDeck(Deck deck) {
    final deckCards =
    widget.cards.where((card) => card.deckId == deck.id).toList();

    // ВАЖНО: если у колоды нет карточек/файлов внутри — ничего не происходит.
    if (deckCards.isEmpty) {
      return;
    }

    final mappedCards = deckCards
        .map(
        (card) => {
      'Thesis': card.question.toString(),
      'Answer': card.answer.toString(),
    },
    )
        .toList();

    final thesisState = thesisScreenKey.currentState;
    if (thesisState != null) {
      thesisState.setCards(mappedCards);
      thesisState.showDeckState();
    }

    debugPrint('Play tapped: ${deck.name}, state=${mainShellKey.currentState}');
    mainShellKey.currentState?.openReviewScreen();
    if (widget.onPlayDeck != null) {
      widget.onPlayDeck!(deck);
    } else {
      debugPrint('Play deck: ${deck.id} (${deck.name})');
    }
  }

  Future<void> _openCreateDeckDialog() async {
    final nameCtrl = TextEditingController();

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Новая колода'),
        content: TextField(
          controller: nameCtrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Название колоды'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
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
          name: nameCtrl.text.trim(),
        ),
      );
    }
  }

  Future<void> _openRenameDeckDialog(Deck deck) async {
    final nameCtrl = TextEditingController(text: deck.name);

    final renamed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Переименовать колоду'),
        content: TextField(
          controller: nameCtrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Новое название'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx, true);
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );

    if (renamed == true && mounted) {
      widget.onUpdateDeck(deck.copyWith(name: nameCtrl.text.trim()));
    }
  }

  void _deleteDeck(Deck deck) {
    if (_currentDeckId == deck.id) {
      setState(() => _currentDeckId = null);
    }
    widget.onDeleteDeck(deck.id);
  }

  @override
  Widget build(BuildContext context) {
    final currentDeck = _currentDeck;
    final decks = _visibleDecks;
    final cards = _visibleCards;
    final isEmpty = decks.isEmpty && cards.isEmpty;

    return Scaffold(
      appBar: AppBar(
        leading: currentDeck != null
            ? IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => setState(() => _currentDeckId = null),
        )
            : null,
        title: Text(
          currentDeck?.name ?? 'Менеджер',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        actions: [
          if (currentDeck == null)
            IconButton(
              onPressed: _openCreateDeckDialog,
              icon: const Icon(Icons.create_new_folder_outlined, size: 24),
              tooltip: 'Создать колоду',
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
                hintText: currentDeck == null
                    ? 'Поиск по колодам и карточкам'
                    : 'Поиск по карточкам в колоде',
                prefixIcon: Icon(
                  Icons.search,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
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
                  selected: _filter == _ManagerFilter.all,
                  onTap: () => setState(() => _filter = _ManagerFilter.all),
                ),
                const SizedBox(width: 8),
                _FilterChipButton(
                  label: 'Избранное',
                  selected: _filter == _ManagerFilter.favorites,
                  onTap: () =>
                      setState(() => _filter = _ManagerFilter.favorites),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Expanded(
              child: isEmpty
                  ? Center(
                child: Text(
                  currentDeck == null
                      ? 'Пока пусто.\nСоздайте колоду сверху или добавьте карточку через «+».'
                      : 'В этой колоде пока нет карточек.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              )
                  : ListView(
                children: [
                  for (final deck in decks) ...[
                    _DeckTile(
                      deck: deck,
                      cardsCount: widget.cards
                          .where((c) => c.deckId == deck.id)
                          .length,
                      onOpen: () =>
                          setState(() => _currentDeckId = deck.id),
                      onPlay: () => _handlePlayDeck(deck),
                      onToggleFavorite: () => widget.onUpdateDeck(
                        deck.copyWith(isFavorite: !deck.isFavorite),
                      ),
                      onRename: () => _openRenameDeckDialog(deck),
                      onDelete: () => _deleteDeck(deck),
                    ),
                    const SizedBox(height: 10),
                  ],
                  for (final card in cards) ...[
                    _CardTile(
                      card: card,
                      onToggleFavorite: () => widget.onUpdateCard(
                        card.copyWith(isFavorite: !card.isFavorite),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeckTile extends StatelessWidget {
  final Deck deck;
  final int cardsCount;
  final VoidCallback onOpen;
  final VoidCallback onPlay;
  final VoidCallback onToggleFavorite;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  const _DeckTile({
    required this.deck,
    required this.cardsCount,
    required this.onOpen,
    required this.onPlay,
    required this.onToggleFavorite,
    required this.onRename,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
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
                      deck.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$cardsCount карточек',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (deck.isFavorite)
                const Padding(
                  padding: EdgeInsets.only(right: 4),
                  child: Icon(
                    Icons.star_rounded,
                    size: 20,
                    color: AppColors.warning,
                  ),
                ),
              IconButton(
                onPressed: onPlay,
                icon: const Icon(Icons.play_arrow_rounded, size: 22),
                color: AppColors.primary,
                tooltip: 'Запустить колоду',
                visualDensity: VisualDensity.compact,
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, size: 20),
                onSelected: (value) {
                  switch (value) {
                    case 'fav':
                      onToggleFavorite();
                    case 'rename':
                      onRename();
                    case 'delete':
                      onDelete();
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'fav',
                    child: Text(
                      deck.isFavorite ? 'Убрать из избранного' : 'В избранное',
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'rename',
                    child: Text('Переименовать'),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Удалить',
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
  }
}

class _CardTile extends StatelessWidget {
  final Flashcard card;
  final VoidCallback onToggleFavorite;

  const _CardTile({required this.card, required this.onToggleFavorite});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: Icon(
            Icons.style_outlined,
            size: 20,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        title: Text(
          card.question,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            card.answer,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        trailing: IconButton(
          icon: Icon(
            card.isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
            color: card.isFavorite
                ? AppColors.warning
                : Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          onPressed: onToggleFavorite,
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
    final colors = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : colors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : colors.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}