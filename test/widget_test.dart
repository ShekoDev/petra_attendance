import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petra_attendance/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const PetraApp());

    // Basic check to see if app starts
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
