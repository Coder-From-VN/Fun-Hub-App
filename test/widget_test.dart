import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:funhub_mobile/main.dart';

void main() {
  // Home's Modules tab reads shared_preferences (subscription trackers);
  // without a mock, SharedPreferences.getInstance() never resolves in the
  // test environment, leaving the tab on a spinner forever.
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  // pumpAndSettle() can't be used to cross the splash sequence: it bails out
  // as soon as no frame is scheduled, which happens in the gaps between
  // Timer.periodic ticks. Explicit duration pumps are used instead.
  testWidgets('splash runs scramble -> standing by -> complete -> Home', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: FunHubApp()));

    expect(find.text('STANDING BY'), findsNothing);
    expect(find.text('COMPLETE'), findsNothing);

    // Past the 1200ms scramble: digits settle on 666 and "STANDING BY" shows.
    await tester.pump(const Duration(milliseconds: 1250));
    expect(find.text('666'), findsOneWidget);
    expect(find.text('STANDING BY'), findsOneWidget);

    // Past the 800ms standing-by hold: "COMPLETE" flashes.
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('COMPLETE'), findsOneWidget);

    // Past the 600ms complete hold: hands off to Home.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(find.text('No modules installed yet.'), findsOneWidget);
  });

  testWidgets('tapping the splash skips straight to Home', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: FunHubApp()));
    await tester.pump(const Duration(milliseconds: 300)); // still scrambling

    await tester.tapAt(Offset.zero);
    await tester.pump(const Duration(milliseconds: 600)); // complete hold
    await tester.pumpAndSettle();

    expect(find.text('No modules installed yet.'), findsOneWidget);
  });

  testWidgets('Home nav bar switches tabs to the Modules launcher', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: FunHubApp()));
    await tester.pump(const Duration(milliseconds: 2600));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Modules').first);
    await tester.pumpAndSettle();

    expect(find.text('Countdown'), findsOneWidget);
  });

  testWidgets('opening the Countdown module and adding a subscription', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: FunHubApp()));
    await tester.pump(const Duration(milliseconds: 2600));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Modules').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Countdown'));
    await tester.pumpAndSettle();

    expect(find.text('No subscriptions tracked yet.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'YouTube Premium');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('YouTube Premium'), findsOneWidget);
    expect(find.text('No subscriptions tracked yet.'), findsNothing);
  });
}
