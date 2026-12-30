import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/features/onboarding/presentation/providers/onboarding_provider.dart';

class _HomeStageNotifier extends AppStageNotifier {
  @override
  AppStage build() => AppStage.home;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('WeeklyByte shell renders Riverpod navigation destinations',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appStageProvider.overrideWith(_HomeStageNotifier.new),
        ],
        child: const WeeklyByteApp(),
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

  testWidgets('Splash transitions to onboarding and Skip enters main shell',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: WeeklyByteApp(),
      ),
    );

    // Animated splash screen renders WeeklyByte branding.
    expect(find.text('WeeklyByte'), findsOneWidget);
    expect(find.text('Your weekly markets, stalls & deals'), findsOneWidget);

    // Wait for splash timer to transition into onboarding.
    await tester.pump(const Duration(milliseconds: 2000));
    await tester.pumpAndSettle();

    expect(find.text('Discover Weekly Markets Nearby'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    // Tapping Skip navigates directly into the main app shell.
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Markets'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
  });
}
