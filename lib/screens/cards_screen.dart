import 'package:material_ui/material_ui.dart';
import '../models/flashcard_models.dart';
import '../theme/app_colors.dart';

class CardsScreen extends StatefulWidget {
  final Deck deck;
  final List<Flashcard> cards;
  final ValueChanged<Flashcard> onAddCard;
  final ValueChanged<Flashcard> onUpdateCard;
  final ValueChanged<String> onDeleteCard;

  const CardsScreen({
    super.key,
    required this.deck,
    required this.cards,
    required this.onAddCard,
    required this.onUpdateCard,
    required this.onDeleteCard,
  });

  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  bool _onlyFavorites = false;
  bool _sortByQuestion = false;

  Future<void> _openCardEditor({Flashcard? existing}) async {
    final qCtrl = TextEditingController(text: existing?.question ?? '');
    final aCtrl = TextEditingController(text: existing?.answer ?? '');

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              existing == null ? 'Новая карточка' : 'Редактировать карточку',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: qCtrl,
              decoration: const InputDecoration(hintText: 'Вопрос / термин'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: aCtrl,
              maxLines: 3,
              decoration: const InputDecoration(hintText: 'Ответ / определение'),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () {
                if (qCtrl.text.trim().isEmpty || aCtrl.text.trim().isEmpty) return;
                Navigator.pop(ctx, true);
              },
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && mounted) {
      if (existing == null) {
        widget.onAddCard(
          Flashcard(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            deckId: widget.deck.id,
            question: qCtrl.text.trim(),
            answer: aCtrl.text.trim(),
          ),
        );
      } else {
        widget.onUpdateCard(
          existing.copyWith(
            question: qCtrl.text.trim(),
            answer: aCtrl.text.trim(),
          ),
        );
      }
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = widget.cards
        .where((c) => !_onlyFavorites || c.isFavorite)
        .toList();

    if (_sortByQuestion) {
      list.sort((a, b) => a.question.compareTo(b.question));
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Карточки',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            Text(
              widget.deck.title,
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Добавить карточку',
            onPressed: () => _openCardEditor(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            Row(
              children: [
                ChoiceChip(
                  label: const Text('Все карточки'),
                  selected: !_onlyFavorites,
                  onSelected: (_) => setState(() => _onlyFavorites = false),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Избранные'),
                  selected: _onlyFavorites,
                  onSelected: (_) => setState(() => _onlyFavorites = true),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${list.length} карточек',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                TextButton.icon(
                  onPressed: () => setState(() => _sortByQuestion = !_sortByQuestion),
                  icon: const Icon(Icons.sort, size: 16),
                  label: Text(
                    _sortByQuestion ? 'По алфавиту' : 'По умолчанию',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Expanded(
              child: list.isEmpty
                  ? const Center(
                      child: Text(
                        'В этой теме пока нет карточек.\nНажмите «+» сверху, чтобы добавить.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : ListView.separated(
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final card = list[index];
                        return Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            title: Text(
                              card.question,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                card.answer,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    card.isFavorite
                                        ? Icons.star_rounded
                                        : Icons.star_border_rounded,
                                    color: card.isFavorite
                                        ? AppColors.warning
                                        : AppColors.textSecondary,
                                  ),
                                  onPressed: () {
                                    widget.onUpdateCard(
                                      card.copyWith(isFavorite: !card.isFavorite),
                                    );
                                    setState(() {});
                                  },
                                ),
                                PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      _openCardEditor(existing: card);
                                    } else if (value == 'delete') {
                                      widget.onDeleteCard(card.id);
                                      setState(() {});
                                    }
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(value: 'edit', child: Text('Редактировать')),
                                    PopupMenuItem(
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
