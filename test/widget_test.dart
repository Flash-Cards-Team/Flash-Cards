import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flash_cards/main.dart';
import 'package:flash_cards/models/flashcard_models.dart';
import 'package:flash_cards/screens/create_card_screen.dart';
import 'package:flash_cards/theme/app_theme.dart';

void main() {
  testWidgets('FlashCardsApp renders initial screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FlashCardsApp());
    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Менеджер'), findsWidgets);
    expect(find.text('Менеджер').first, findsOneWidget);
  });

  testWidgets('profile shows username and opens settings', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FlashCardsApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Профиль').last);
    await tester.pumpAndSettle();

    expect(find.text('Пользователь'), findsOneWidget);
    expect(find.text('Настройки'), findsOneWidget);

    await tester.tap(find.text('Настройки'));
    await tester.pumpAndSettle();

    expect(find.text('Тема приложения'), findsOneWidget);
    expect(find.text('Светлая'), findsOneWidget);
    expect(find.text('Тёмная'), findsOneWidget);
    expect(find.text('Редактировать профиль'), findsOneWidget);

    await tester.tap(find.text('Тёмная'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );

    await tester.tap(find.text('Редактировать профиль'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Новое имя');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();

    expect(find.text('Новое имя'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('Новое имя'), findsOneWidget);
  });

  testWidgets('settings can be reset and profile can be logged out', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FlashCardsApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Профиль').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Настройки'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Тёмная'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сбросить настройки'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сбросить'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('Пользователь'), findsOneWidget);

    await tester.tap(find.text('Настройки'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Выйти из профиля'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Выйти'));
    await tester.pumpAndSettle();

    expect(find.text('Авторизация'), findsOneWidget);
    expect(find.text('Экран авторизации пока в разработке'), findsOneWidget);
  });

  testWidgets('creates a card from the add button', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FlashCardsApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField).first,
      'Что изучает биология?',
    );
    await tester.tap(find.text('Ответ'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).first,
      'Наука о живых организмах.',
    );
    await tester.tap(find.byTooltip('Сохранить'));
    await tester.pumpAndSettle();

    expect(find.text('Что изучает биология?'), findsOneWidget);
    expect(find.text('Наука о живых организмах.'), findsOneWidget);
  });

  testWidgets('question and answer fields allow 5,000 characters', (
    WidgetTester tester,
  ) async {
    await pumpWidgetAndOpenCardCreation(tester);

    final longText = List.filled(5001, 'a').join();
    var questionField = tester.widget<TextField>(find.byType(TextField).first);
    expect(questionField.maxLength, 5000);
    await tester.enterText(find.byType(TextField).first, longText);
    await tester.pump();

    questionField = tester.widget<TextField>(find.byType(TextField).first);
    expect(questionField.controller!.text.length, 5000);
    expect(find.text('5000/5000'), findsOneWidget);

    await tester.tap(find.text('Ответ'));
    await tester.pumpAndSettle();
    final answerField = tester.widget<TextField>(find.byType(TextField).first);
    expect(answerField.maxLength, 5000);
    await tester.enterText(find.byType(TextField).first, longText);
    await tester.pump();

    expect(answerField.controller!.text.length, 5000);
    expect(find.text('5000/5000'), findsOneWidget);
  });

  testWidgets('creates and selects a deck from card creation', (
    WidgetTester tester,
  ) async {
    await pumpWidgetAndOpenCardCreation(tester);

    await tester.tap(find.text('Без колоды'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Создать колоду'));
    await tester.pumpAndSettle();

    final deckDialog = find.byType(AlertDialog);
    final deckNameField = find.descendant(
      of: deckDialog,
      matching: find.byType(TextField),
    );
    await tester.enterText(deckNameField, 'Новая колода');
    await tester.tap(find.widgetWithText(FilledButton, 'Создать'));
    await tester.pumpAndSettle();

    expect(find.text('Новая колода'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField).first,
      'Вопрос в новой колоде',
    );
    await tester.tap(find.text('Ответ'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Ответ');
    await tester.tap(find.byTooltip('Сохранить'));
    await tester.pumpAndSettle();

    expect(find.text('Новая колода'), findsOneWidget);
    await tester.tap(find.text('Новая колода'));
    await tester.pumpAndSettle();
    expect(find.text('Вопрос в новой колоде'), findsOneWidget);
  });

  testWidgets('creates and selects a custom topic', (
    WidgetTester tester,
  ) async {
    await pumpWidgetAndOpenCardCreation(tester);

    expect(find.text('Без колоды'), findsOneWidget);
    await tester.ensureVisible(find.text('Создать тему'));
    await tester.tap(find.text('Создать тему'));
    await tester.pumpAndSettle();
    final topicDialog = find.byType(AlertDialog);
    final topicField = find.descendant(
      of: topicDialog,
      matching: find.byType(TextField),
    );
    await tester.enterText(topicField, 'Астрономия');
    expect(tester.widget<TextField>(topicField).controller!.text, 'Астрономия');
    final addTopicButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Добавить'),
    );
    expect(addTopicButton.onPressed, isNotNull);
    await tester.tap(find.widgetWithText(FilledButton, 'Добавить'));
    await tester.pumpAndSettle();

    expect(find.text('Новая тема'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(Card).last,
        matching: find.text('Астрономия'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Закрыть'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Биология'));
    await tester.tap(find.text('Биология'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(find.text('Астрономия'), findsOneWidget);
  });

  testWidgets('card content field uses dark surfaces in dark mode', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: const CreateCardScreen(decks: []),
      ),
    );

    final theme = Theme.of(tester.element(find.byType(CreateCardScreen)));
    final contentSurface = tester.widget<Container>(
      find.byKey(const Key('card-content-surface')),
    );
    final textField = tester.widget<TextField>(find.byType(TextField).first);

    expect(theme.brightness, Brightness.dark);
    expect(
      (contentSurface.decoration! as BoxDecoration).color,
      theme.colorScheme.surfaceContainerLow,
    );
    expect(
      textField.decoration!.fillColor,
      theme.colorScheme.surfaceContainerHighest,
    );
  });

  testWidgets('saves Russian content, topic, and tags', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: _CardCreationHarness()));
    await tester.tap(find.text('Открыть форму'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Биология'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('История'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Добавить тег'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Добавить тег'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'анатомия');
    await tester.tap(find.text('Добавить'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byType(TextField).first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).first,
      'Что изучает биология?',
    );
    await tester.ensureVisible(find.text('Ответ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ответ'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(TextField).first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).first,
      'Наука о живых организмах.',
    );
    await tester.tap(find.byTooltip('Сохранить'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Что изучает биология?|Наука о живых организмах.|История|анатомия',
      ),
      findsOneWidget,
    );
  });

  testWidgets('creates nested decks inside another deck and navigates back', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FlashCardsApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Создать колоду'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'Биология',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Создать'));
    await tester.pumpAndSettle();

    expect(find.text('Биология'), findsOneWidget);
    await tester.tap(find.text('Биология'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Создать колоду'));
    await tester.pumpAndSettle();
    expect(find.text('Новая подколода'), findsOneWidget);
    expect(find.text('Внутри: Биология'), findsOneWidget);

    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'Ботаника',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Создать'));
    await tester.pumpAndSettle();

    expect(find.text('Ботаника'), findsOneWidget);
    await tester.tap(find.text('Ботаника'));
    await tester.pumpAndSettle();

    expect(find.text('Ботаника'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(find.text('Биология'), findsOneWidget);
    expect(find.text('Ботаника'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('Менеджер'), findsWidgets);
    expect(find.text('1 подколод • 0 карточек'), findsOneWidget);
  });

  testWidgets('deletes a card from the manager', (WidgetTester tester) async {
    await tester.pumpWidget(const FlashCardsApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Вопрос для удаления');
    await tester.tap(find.text('Ответ'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Ответ');
    await tester.tap(find.byTooltip('Сохранить'));
    await tester.pumpAndSettle();

    expect(find.text('Вопрос для удаления'), findsOneWidget);

    await tester.tap(find.byTooltip('Удалить карточку'));
    await tester.pumpAndSettle();

    expect(find.text('Вопрос для удаления'), findsNothing);
  });
}

Future<void> pumpWidgetAndOpenCardCreation(WidgetTester tester) async {
  await tester.pumpWidget(const FlashCardsApp());
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(Icons.add));
  await tester.pumpAndSettle();
}

class _CardCreationHarness extends StatefulWidget {
  const _CardCreationHarness();

  @override
  State<_CardCreationHarness> createState() => _CardCreationHarnessState();
}

class _CardCreationHarnessState extends State<_CardCreationHarness> {
  Flashcard? _savedCard;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              onPressed: () async {
                final card = await Navigator.of(context).push<Flashcard>(
                  MaterialPageRoute(
                    builder: (_) => const CreateCardScreen(decks: []),
                  ),
                );
                if (card != null && mounted) {
                  setState(() => _savedCard = card);
                }
              },
              child: const Text('Открыть форму'),
            ),
            if (_savedCard case final card?)
              Text(
                '${card.question}|${card.answer}|${card.topic}|${card.tags.join(',')}',
              ),
          ],
        ),
      ),
    );
  }
}
