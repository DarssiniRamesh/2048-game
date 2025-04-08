import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_2048/main.dart';

void main() {
  testWidgets('2048 Game app renders', (WidgetTester tester) async {
    await tester.pumpWidget(const Game2048App());
    
    // Basic test to verify the app renders without errors
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}