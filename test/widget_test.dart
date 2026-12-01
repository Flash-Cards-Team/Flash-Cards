import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flash_cards/main.dart';

void main() {
  testWidgets('FlashCardsApp renders initial screen', (WidgetTester tester) async {
    await tester.pumpWidget(const FlashCardsApp());
    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Темы'), findsOneWidget);
  });
}
