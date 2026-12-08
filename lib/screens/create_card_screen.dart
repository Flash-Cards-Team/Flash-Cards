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
  final List<String> additionalTopics;
  final ValueChanged<String>? onTopicCreated;
  final ValueChanged<Deck>? onDeckCreated;

  const CreateCardScreen({
    super.key,
    required this.decks,
    this.existingCard,
    this.additionalTopics = const [],
    this.onTopicCreated,
    this.onDeckCreated,
  });

  @override
  State<CreateCardScreen> createState() => _CreateCardScreenState();
}

class _CreateCardScreenState extends State<CreateCardScreen> {
  ColorScheme get _colorScheme => Theme.of(context).colorScheme;

  late final TextEditingController _questionController;
  late final TextEditingController _answerController;
  late CardDifficulty _selectedDifficulty;
  late String? _selectedDeckId;
  late String _selectedTopic;
  late List<_TopicOption> _topics;
  List<String> _tags = [];
  int _selectedTabIndex = 0;

  static const _maxFieldLength = 5000;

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
    _topics = List.of(_availableTopics);
    for (final topic in widget.additionalTopics) {
      _addTopicOptionIfMissing(topic);
    }
    final existingTopic = widget.existingCard?.topic;
    if (existingTopic != null && existingTopic.trim().isNotEmpty) {
      _addTopicOptionIfMissing(existingTopic);
    }
    _selectedTopic = existingTopic?.trim().isNotEmpty == true
        ? existingTopic!
        : _topics.first.name;
    _tags = List.of(widget.existingCard?.tags ?? const []);
  }

  void _addTopicOptionIfMissing(String name) {
    if (_topics.any(
      (topic) => topic.name.toLowerCase() == name.toLowerCase(),
    )) {
      return;
    }
    _topics.add(
      _TopicOption(name, Icons.label_outline, AppColors.primaryAccent),
    );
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

  Future<void> _openDeckPicker() async {
    final createDeck = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: _colorScheme.surface,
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
            if (widget.onDeckCreated != null)
              ListTile(
                leading: Icon(
                  Icons.create_new_folder_outlined,
                  color: _colorScheme.primary,
                ),
                title: const Text('Создать колоду'),
                onTap: () => Navigator.pop(sheetContext, true),
              ),
            ListTile(
              leading: const Icon(Icons.folder_open_outlined),
              title: const Text('Без колоды'),
              trailing: _selectedDeckId == null
                  ? Icon(Icons.check, color: _colorScheme.primary)
                  : null,
              onTap: () {
                setState(() => _selectedDeckId = null);
                Navigator.pop(sheetContext);
              },
            ),
            for (final deck in widget.decks)
              ListTile(
                leading: Icon(deck.icon, color: _colorScheme.primary),
                title: Text(deck.name),
                trailing: _selectedDeckId == deck.id
                    ? Icon(Icons.check, color: _colorScheme.primary)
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
    if (createDeck == true && mounted) await _createDeck();
  }

  Future<void> _createDeck() async {
    final onDeckCreated = widget.onDeckCreated;
    if (!mounted || onDeckCreated == null) return;

    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _AddDeckDialog(),
    );
    if (name == null || !mounted) return;

    final deck = Deck(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
    );
    onDeckCreated(deck);
    setState(() => _selectedDeckId = deck.id);
  }

  Future<void> _openTopicPicker() async {
    final selectedTopic = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: _colorScheme.surface,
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
            for (final topic in _topics)
              ListTile(
                leading: Icon(topic.icon, color: topic.color),
                title: Text(topic.name),
                trailing: _selectedTopic == topic.name
                    ? Icon(Icons.check, color: _colorScheme.primary)
                    : null,
                onTap: () => Navigator.pop(sheetContext, topic.name),
              ),
          ],
        ),
      ),
    );

    if (selectedTopic == null || !mounted) return;
    setState(() => _selectedTopic = selectedTopic);
  }

  Future<void> _createTopic() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _AddTopicDialog(),
    );
    if (name == null || !mounted) return;

    final trimmedName = name.trim();
    if (trimmedName.isEmpty) return;

    final matchingTopic = _topics.where(
      (topic) => topic.name.toLowerCase() == trimmedName.toLowerCase(),
    );
    final isNewTopic = matchingTopic.isEmpty;
    final topicName = isNewTopic ? trimmedName : matchingTopic.first.name;

    setState(() {
      _addTopicOptionIfMissing(topicName);
      _selectedTopic = topicName;
    });
    if (isNewTopic) {
      widget.onTopicCreated?.call(topicName);
    }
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
    final deckName = selectedDeck.isEmpty
        ? 'Без колоды'
        : selectedDeck.first.name;
    final selectedTopic = _topics.firstWhere(
      (topic) => topic.name == _selectedTopic,
      orElse: () => _topics.first,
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
            icon: Icon(Icons.check, color: _colorScheme.primary),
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
                  color: _colorScheme.primary,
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
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _createTopic,
                icon: const Icon(Icons.add),
                label: const Text('Создать тему'),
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
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.darkSuccess
                      : AppColors.success,
                  icon: Icons.check_circle_outline,
                ),
                const SizedBox(width: 8),
                _buildDifficultyButton(
                  label: 'Средняя',
                  difficulty: CardDifficulty.medium,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.darkWarning
                      : AppColors.warning,
                  icon: Icons.adjust,
                ),
                const SizedBox(width: 8),
                _buildDifficultyButton(
                  label: 'Сложная',
                  difficulty: CardDifficulty.hard,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.darkDanger
                      : AppColors.danger,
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
          avatar: Icon(Icons.add, color: _colorScheme.primary, size: 18),
          label: const Text('Добавить тег'),
          labelStyle: TextStyle(
            color: _colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
          backgroundColor: _colorScheme.primaryContainer,
          side: BorderSide.none,
        ),
        for (final tag in _tags)
          InputChip(
            label: Text(tag),
            onDeleted: () => setState(() => _tags.remove(tag)),
            backgroundColor: _colorScheme.surfaceContainerHighest,
            side: BorderSide(color: _colorScheme.outlineVariant),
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
                color: isSelected
                    ? _colorScheme.primary
                    : _colorScheme.outlineVariant,
                width: isSelected ? 2.5 : 1,
              ),
            ),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected
                  ? _colorScheme.primary
                  : _colorScheme.onSurfaceVariant,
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
      key: const Key('card-content-surface'),
      height: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              maxLines: null,
              maxLength: _maxFieldLength,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: hint,
                filled: true,
                fillColor: _colorScheme.surfaceContainerHighest,
                hintStyle: TextStyle(color: _colorScheme.onSurfaceVariant),
                border: InputBorder.none,
                counterText: '',
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: Text(
              '${controller.text.length}/$_maxFieldLength',
              style: TextStyle(
                color: _colorScheme.onSurfaceVariant,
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
                : _colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? color : _colorScheme.outlineVariant,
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

class _AddDeckDialog extends StatefulWidget {
  const _AddDeckDialog();

  @override
  State<_AddDeckDialog> createState() => _AddDeckDialogState();
}

class _AddDeckDialogState extends State<_AddDeckDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Новая колода'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(hintText: 'Название колоды'),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Создать')),
      ],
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

class _AddTopicDialog extends StatefulWidget {
  const _AddTopicDialog();

  @override
  State<_AddTopicDialog> createState() => _AddTopicDialogState();
}

class _AddTopicDialogState extends State<_AddTopicDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final topic = _controller.text.trim();
    if (topic.isEmpty) {
      setState(() => _errorText = 'Введите название темы');
      return;
    }
    Navigator.pop(context, topic);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Новая тема'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(
          hintText: 'Например: астрономия',
          errorText: _errorText,
        ),
        onChanged: (_) {
          if (_errorText != null) {
            setState(() => _errorText = null);
          }
        },
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Добавить')),
      ],
    );
  }
}
