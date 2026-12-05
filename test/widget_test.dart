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
