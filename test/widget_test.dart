// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:google_reminder/app.dart';
import 'package:google_reminder/utils/constants.dart';

void main() {
  testWidgets('App shows app name on splash', (WidgetTester tester) async {
    // Build our app wrapped with ProviderScope
    await tester.pumpWidget(ProviderScope(child: const MyApp()));

    // Allow any frames/animations to settle
    await tester.pumpAndSettle();

    // Verify that the app name is shown on the splash screen
    expect(find.text(AppConstants.appName), findsOneWidget);
  });
}
