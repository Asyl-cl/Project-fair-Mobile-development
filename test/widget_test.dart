import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('App starts at splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const TarazRunnerApp());

    expect(find.text('French dessert collector'), findsOneWidget);
    expect(find.text('Game Start'), findsOneWidget);
  });
}
