import 'package:material_ui/material_ui.dart';

import '../models/flashcard_models.dart';
import '../widgets/placeholder_screen.dart';
import 'create_card_screen.dart';
import 'manager_screen.dart';
import 'review_screen.dart';
import 'profile_screen.dart';

final GlobalKey<MainShellState> mainShellKey = GlobalKey<MainShellState>();

class MainShell extends StatefulWidget {
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final VoidCallback onLogout;

  const MainShell({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.onLogout,
  });

  @override
  State<MainShell> createState() => MainShellState();
}

class MainShellState extends State<MainShell> {
  // 0: Главная
  // 1: Менеджер
  // 2: Повторение
  // 3: Профиль
  int _currentIndex = 0;

  void switchTab(int index) {
    if (index >= 0 && index <= 3) {
      setState(() => _currentIndex = index);
    }
  }

  void openReviewScreen() {
    switchTab(2);
  }

  final List<Deck> _decks = [];
  final List<Flashcard> _cards = [];
  final List<String> _customTopics = [];

  void _addDeck(Deck deck) {
    setState(() => _decks.insert(0, deck));
  }

  void _updateDeck(Deck updated) {
    setState(() {
      final idx = _decks.indexWhere((d) => d.id == updated.id);
      if (idx != -1) {
        _decks[idx] = updated;
      }
    });
  }

  void _deleteDeck(String deckId) {
    setState(() {
      final deletedIdx = _decks.indexWhere((d) => d.id == deckId);
      final parentId = deletedIdx == -1 ? null : _decks[deletedIdx].parentId;
      _decks.removeWhere((d) => d.id == deckId);
      for (var i = 0; i < _decks.length; i++) {
        if (_decks[i].parentId == deckId) {
          _decks[i] = _decks[i].copyWith(
            parentId: parentId,
            clearParent: parentId == null,
          );
        }
      }
      for (var i = 0; i < _cards.length; i++) {
        if (_cards[i].deckId == deckId) {
          _cards[i] = _cards[i].copyWith(
            deckId: parentId,
            clearDeck: parentId == null,
          );
        }
      }
    });
  }

  void _deleteCard(String cardId) {
    setState(() {
      _cards.removeWhere((c) => c.id == cardId);
    });
  }

  void _updateCard(Flashcard updated) {
    setState(() {
      final idx = _cards.indexWhere((c) => c.id == updated.id);
      if (idx != -1) {
        _cards[idx] = updated;
      }
    });
  }

  void _addCustomTopic(String topic) {
    if (_customTopics.any(
      (existing) => existing.toLowerCase() == topic.toLowerCase(),
    )) {
      return;
    }
    setState(() => _customTopics.add(topic));
  }

  Future<void> _openCreateCard() async {
    final card = await Navigator.of(context).push<Flashcard>(
      MaterialPageRoute(
        builder: (_) => CreateCardScreen(
          decks: _decks,
          additionalTopics: _customTopics,
          onTopicCreated: _addCustomTopic,
          onDeckCreated: _addDeck,
        ),
      ),
    );
    if (card != null && mounted) {
      setState(() => _cards.insert(0, card));
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const PlaceholderScreen(title: 'Главная'),
      ManagerScreen(
        decks: _decks,
        cards: _cards,
        onAddDeck: _addDeck,
        onUpdateDeck: _updateDeck,
        onDeleteDeck: _deleteDeck,
        onUpdateCard: _updateCard,
        onDeleteCard: _deleteCard,
      ),
      ThesisScreen(key: thesisScreenKey),
      ProfileScreen(
        themeMode: widget.themeMode,
        onThemeModeChanged: widget.onThemeModeChanged,
        onLogout: widget.onLogout, // новое
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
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
                    icon: Icons.folder_copy_outlined,
                    label: 'Менеджер',
                    selected: _currentIndex == 1,
                    onTap: () => setState(() => _currentIndex = 1),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: GestureDetector(
                      onTap: _openCreateCard,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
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
    final colors = Theme.of(context).colorScheme;
    final color = selected ? colors.primary : colors.onSurfaceVariant;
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
