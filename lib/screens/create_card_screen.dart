import 'package:material_ui/material_ui.dart';

import '../models/flashcard_models.dart';
import '../theme/app_colors.dart';

class _TopicOption {
  final String name;
  final IconData icon;
  final Color color;

  const _TopicOption(this.name, this.icon, this.color);
}

class CreateCardScreen extends StatefulWidget {
  final List<Deck> decks;
  final Flashcard? existingCard;

  const CreateCardScreen({super.key, required this.decks, this.existingCard});

  @override
  State<CreateCardScreen> createState() => _CreateCardScreenState();
}

class _CreateCardScreenState extends State<CreateCardScreen> {
  late final TextEditingController _questionController;
  late final TextEditingController _answerController;
  late CardDifficulty _selectedDifficulty;
  late String? _selectedDeckId;
  String _selectedTopic = 'Биология';
  List<String> _tags = [];
  int _selectedTabIndex = 0;

  static const _availableTopics = [
    _TopicOption('Биология', Icons.eco, AppColors.primaryAccent),
    _TopicOption('Английский', Icons.language, AppColors.primary),
    _TopicOption('История', Icons.account_balance, AppColors.warning),
    _TopicOption('Математика', Icons.calculate, AppColors.primary),
    _TopicOption('Программирование', Icons.code, AppColors.success),
  ];

  @override
  void initState() {
    super.initState();
    _questionController = TextEditingController(
      text: widget.existingCard?.question ?? '',
    );
    _answerController = TextEditingController(
      text: widget.existingCard?.answer ?? '',
    );
    _selectedDifficulty =
        widget.existingCard?.difficulty ?? CardDifficulty.easy;
    _selectedDeckId = widget.existingCard?.deckId;
    _selectedTopic = widget.existingCard?.topic ?? _availableTopics.first.name;
    _tags = List.of(widget.existingCard?.tags ?? const []);
  }

  @override
  void dispose() {
    _questionController.dispose();
    _answerController.dispose();
    super.dispose();
  }

  void _saveCard() {
    final question = _questionController.text.trim();
    final answer = _answerController.text.trim();

    if (question.isEmpty) {
      setState(() => _selectedTabIndex = 0);
      _showMessage('Введите вопрос');
      return;
    }
    if (answer.isEmpty) {
      setState(() => _selectedTabIndex = 1);
      _showMessage('Введите ответ');
      return;
    }

    Navigator.of(context).pop(
      Flashcard(
        id:
            widget.existingCard?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        deckId: _selectedDeckId,
        question: question,
        answer: answer,
        topic: _selectedTopic,
        tags: List.unmodifiable(_tags),
        isFavorite: widget.existingCard?.isFavorite ?? false,
        difficulty: _selectedDifficulty,
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _openDeckPicker() {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Text(
                'Выберите колоду',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.folder_open_outlined),
              title: const Text('Корень'),
              trailing: _selectedDeckId == null
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () {
                setState(() => _selectedDeckId = null);
                Navigator.pop(sheetContext);
              },
            ),
            for (final deck in widget.decks)
              ListTile(
                leading: Icon(deck.icon, color: AppColors.primary),
                title: Text(deck.name),
                trailing: _selectedDeckId == deck.id
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () {
                  setState(() => _selectedDeckId = deck.id);
                  Navigator.pop(sheetContext);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openTopicPicker() {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Text(
                'Выберите тему',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
            for (final topic in _availableTopics)
              ListTile(
                leading: Icon(topic.icon, color: topic.color),
                title: Text(topic.name),
                trailing: _selectedTopic == topic.name
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () {
                  setState(() => _selectedTopic = topic.name);
                  Navigator.pop(sheetContext);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openAddTagDialog() async {
    final tag = await showDialog<String>(
      context: context,
      builder: (_) => const _AddTagDialog(),
    );

    if (tag != null && tag.isNotEmpty && !_tags.contains(tag)) {
      setState(() => _tags.add(tag));
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedDeck = widget.decks.where(
      (deck) => deck.id == _selectedDeckId,
    );
    final deckName = selectedDeck.isEmpty ? 'Корень' : selectedDeck.first.name;
    final selectedTopic = _availableTopics.firstWhere(
      (topic) => topic.name == _selectedTopic,
      orElse: () => _availableTopics.first,
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.close),
          tooltip: 'Закрыть',
        ),
        title: Text(
          widget.existingCard == null
              ? 'Создание карточки'
              : 'Редактирование карточки',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: _saveCard,
            icon: const Icon(Icons.check, color: AppColors.primary),
            tooltip: 'Сохранить',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [_buildTab('Вопрос', 0), _buildTab('Ответ', 1)]),
            const SizedBox(height: 16),
            _buildTextInput(),
            const SizedBox(height: 24),
            const Text(
              'Колода',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                onTap: _openDeckPicker,
                leading: Icon(
                  selectedDeck.isEmpty
                      ? Icons.folder_open_outlined
                      : selectedDeck.first.icon,
                  color: AppColors.primary,
                ),
                title: Text(deckName),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Тема',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                onTap: _openTopicPicker,
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: selectedTopic.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    selectedTopic.icon,
                    color: selectedTopic.color,
                    size: 20,
                  ),
                ),
                title: Text(_selectedTopic),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Теги',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            _buildTagsSection(),
            const SizedBox(height: 24),
            const Text(
              'Сложность',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildDifficultyButton(
                  label: 'Легкая',
                  difficulty: CardDifficulty.easy,
                  color: AppColors.success,
                  icon: Icons.check_circle_outline,
                ),
                const SizedBox(width: 8),
                _buildDifficultyButton(
                  label: 'Средняя',
                  difficulty: CardDifficulty.medium,
                  color: AppColors.warning,
                  icon: Icons.adjust,
                ),
                const SizedBox(width: 8),
                _buildDifficultyButton(
                  label: 'Сложная',
                  difficulty: CardDifficulty.hard,
                  color: AppColors.danger,
                  icon: Icons.local_fire_department_outlined,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTagsSection() {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ActionChip(
          onPressed: _openAddTagDialog,
          avatar: const Icon(Icons.add, color: AppColors.primary, size: 18),
          label: const Text('Добавить тег'),
          labelStyle: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
          backgroundColor: AppColors.primarySoft,
          side: BorderSide.none,
        ),
        for (final tag in _tags)
          InputChip(
            label: Text(tag),
            onDeleted: () => setState(() => _tags.remove(tag)),
            backgroundColor: AppColors.surface,
            side: const BorderSide(color: AppColors.border),
          ),
      ],
    );
  }

  Widget _buildTab(String title, int index) {
    final isSelected = _selectedTabIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedTabIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected ? AppColors.primary : AppColors.border,
                width: isSelected ? 2.5 : 1,
              ),
            ),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextInput() {
    final controller = _selectedTabIndex == 0
        ? _questionController
        : _answerController;
    final hint = _selectedTabIndex == 0
        ? 'Введите вопрос...'
        : 'Введите ответ...';

    return Container(
      height: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              maxLines: null,
              maxLength: 100,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: hint,
                border: InputBorder.none,
                counterText: '',
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: Text(
              '${controller.text.length}/100',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDifficultyButton({
    required String label,
    required CardDifficulty difficulty,
    required Color color,
    required IconData icon,
  }) {
    final isSelected = _selectedDifficulty == difficulty;

    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedDifficulty = difficulty),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected
                ? color.withValues(alpha: 0.08)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? color : AppColors.border,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddTagDialog extends StatefulWidget {
  const _AddTagDialog();

  @override
  State<_AddTagDialog> createState() => _AddTagDialogState();
}

class _AddTagDialogState extends State<_AddTagDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Новый тег'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(hintText: 'Например: анатомия'),
        onSubmitted: (value) => Navigator.pop(context, value.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: const Text('Добавить'),
        ),
      ],
    );
  }
}
