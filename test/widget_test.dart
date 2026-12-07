import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flash_cards/main.dart';
import 'package:flash_cards/models/flashcard_models.dart';
import 'package:flash_cards/screens/create_card_screen.dart';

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
