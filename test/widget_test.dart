// This is a basic Flutter widget test for StatusBadgeWidget.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabeeb/widgets/status_badge_widget.dart';

void main() {
  group('StatusBadgeWidget Tests', () {
    testWidgets('Renders correct label for AppointmentStatus.available', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StatusBadgeWidget(status: AppointmentStatus.available),
          ),
        ),
      );

      expect(find.text('Available'), findsOneWidget);
      expect(find.byType(StatusBadgeWidget), findsOneWidget);
    });

    testWidgets('Renders correct label for String "completed"', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StatusBadgeWidget(status: 'completed'),
          ),
        ),
      );

      expect(find.text('Completed'), findsOneWidget);
    });

    testWidgets('Renders correct label for String "cancelled"', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StatusBadgeWidget(status: 'cancelled'),
          ),
        ),
      );

      expect(find.text('Cancelled'), findsOneWidget);
    });

    testWidgets('Renders correct label for AppointmentStatus.online', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StatusBadgeWidget(status: AppointmentStatus.online),
          ),
        ),
      );

      expect(find.text('Online'), findsOneWidget);
    });
  });
}
