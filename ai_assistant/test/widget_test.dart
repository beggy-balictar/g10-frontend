import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ai_assistant_frontend/screen/landing_page.dart';

void main() {
  testWidgets('Landing page "Get Started" opens the login route', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: const LandingPage(),
        routes: {
          '/login': (_) => const Scaffold(body: Text('Login route')),
        },
      ),
    );
    // Let the entrance animations finish (the background animation repeats forever,
    // so pumpAndSettle can't be used).
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Login route'), findsOneWidget);
  });
}
