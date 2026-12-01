import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trafficsign_recognition/shared/widgets/main_shell.dart';

void main() {
  testWidgets('Home is shown first and nav switches to History', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: MainShell()));

    expect(find.text('Take photo'), findsOneWidget);
    expect(find.text('Signs you have recognized'), findsNothing);

    await tester.tap(find.byIcon(Icons.history_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Signs you have recognized'), findsOneWidget);
    expect(find.text('Take photo'), findsNothing);
  });
}