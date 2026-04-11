import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:diary_app/main.dart';

void main() {
  testWidgets('Diary app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const DiaryApp());

    // Because the app loads data from the database in initState,
    // we need to wait for it to complete.
    // In a real test environment, we should mock the DatabaseService.
    await tester.pump();

    // Verify that our app shows the title.
    expect(find.text('📔 Nhật Ký Của Tôi'), findsOneWidget);
    
    // Verify that the empty state message is shown (assuming DB is empty).
    expect(find.text('Chưa có nhật ký nào'), findsOneWidget);

    // Verify that the add button is present.
    expect(find.byIcon(Icons.add), findsOneWidget);
  });
}
