import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:english_caseettle/app/app.dart';
import 'package:english_caseettle/services/preference_service.dart';
import 'package:english_caseettle/providers/service_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('CassetteScreen UI renders full retro player and controls', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final prefService = PreferenceService(prefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferenceServiceProvider.overrideWithValue(prefService),
        ],
        child: const EnglishCassetteApp(),
      ),
    );

    await tester.pump();

    // Verify Title & Brand
    expect(find.text('영어 찍찍이'), findsOneWidget);
    expect(find.text('POWER'), findsOneWidget);
    expect(find.text('TAPE'), findsOneWidget);

    // Verify Control Buttons
    expect(find.text('-3초'), findsOneWidget);
    expect(find.text('재생'), findsOneWidget);
    expect(find.text('+3초'), findsOneWidget);

    // Verify Auto-Rewind Bar
    expect(find.text('되감기'), findsOneWidget);
    expect(find.text('손을 떼면 바로 재생'), findsOneWidget);

    // Tap Play button
    await tester.tap(find.text('재생'));
    await tester.pump();

    // Tap +3초
    await tester.tap(find.text('+3초'));
    await tester.pump();

    // Tap -3초
    await tester.tap(find.text('-3초'));
    await tester.pump();
  });
}
