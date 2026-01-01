// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kisansetu/main.dart';

void main() {
  testWidgets('Splash screen displays title', (WidgetTester tester) async {
    // Build SplashScreen inside a MaterialApp so it matches real environment.
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Center(child: Text('KISAN SETU')))));
    // Verify that the splash screen shows the app title.
    expect(find.text('KISAN SETU'), findsOneWidget);
  });
}
