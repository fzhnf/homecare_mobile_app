// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homecare_mobile_app/app.dart';
import 'package:homecare_mobile_app/core/network/api_client.dart';

import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    //
    final prefs = await SharedPreferences.getInstance();

    // Create API client
    final apiClient = ApiClient(
      prefs: prefs,
      // NOTE: Update based on actual backend URL
      baseUrl: 'http://10.0.2.2:8000/api/v1',
      enableLogging: true, // Set to false in production
    );

    // Run the app with dependencies
    runApp(HomeCareApp(prefs: prefs, apiClient: apiClient));
    await tester.pumpWidget(HomeCareApp(prefs: prefs, apiClient: apiClient));

    // Verify that our counter starts at 0.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // Tap the '+' icon and trigger a frame.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // Verify that our counter has incremented.
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}
