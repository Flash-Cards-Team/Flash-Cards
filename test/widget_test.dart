import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flash_cards/main.dart';

void main() {
  testWidgets('FlashCardsApp renders initial screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FlashCardsApp());
    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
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

    expect(find.text('Экран в разработке'), findsOneWidget);
  });
}
