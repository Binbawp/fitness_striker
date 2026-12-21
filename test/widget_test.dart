
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitness_striker/app.dart';

void main() {
  testWidgets('FitnessStriker app launches', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: FitnessStrikerApp(),
      ),
    );

    expect(find.text('Welcome to FitnessStriker!'), findsOneWidget);
  });
}
