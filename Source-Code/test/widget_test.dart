import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/app.dart';

void main() {
  testWidgets('WeeklyByte shell renders Riverpod navigation destinations',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: WeeklyByteApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('WeeklyByte'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Markets'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Maps'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
