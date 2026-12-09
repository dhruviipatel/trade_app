// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:trade_app/application/providers.dart';
import 'package:trade_app/domain/models/stock.dart';
import 'package:trade_app/presentation/widgets/quote_tile.dart';

void main() {
  testWidgets('QuoteTile builds without an existing Material ancestor', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          quoteProvider('TEST').overrideWith(
            (ref) => Quote(
              symbol: 'TEST',
              pricePaise: 10000,
              previousPaise: 9500,
              updatedAt: DateTime(2026),
            ),
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(body: QuoteTile(symbol: 'TEST')),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('TEST'), findsOneWidget);
  });
}
