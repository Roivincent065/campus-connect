import 'package:campus_connect/shared/widgets/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('EmptyState renders title, subtitle, and action button',
      (WidgetTester tester) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyState(
            icon: Icons.people_outline,
            title: 'No students yet',
            subtitle: 'Add a student to get started.',
            actionLabel: 'Add Student',
            onAction: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('No students yet'), findsOneWidget);
    expect(find.text('Add a student to get started.'), findsOneWidget);
    expect(find.text('Add Student'), findsOneWidget);

    await tester.tap(find.text('Add Student'));
    expect(tapped, isTrue);
  });
}
