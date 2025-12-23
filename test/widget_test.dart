import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lux_auto_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const LuxAutoApp());

    // Verify that the splash screen is displayed
    expect(find.text('Lux Auto App'), findsOneWidget);
    expect(find.text('Автосервис • Автомойка • Автосалон'), findsOneWidget);
    expect(find.byIcon(Icons.directions_car), findsOneWidget);
  });
}
