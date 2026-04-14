import 'package:flutter_test/flutter_test.dart';
import 'package:game_config/main.dart';

void main() {
  testWidgets('Kiểm tra giao diện cấu hình game', (WidgetTester tester) async {
    // Build app.
    await tester.pumpWidget(const GameConfigApp());

    // Kiểm tra xem tiêu đề có hiển thị không
    expect(find.text('Cấu hình game đố vui'), findsOneWidget);

    // Kiểm tra xem các mục cấu hình có hiển thị không
    expect(find.text('Âm thanh'), findsOneWidget);
    expect(find.text('Điểm cao nhất'), findsOneWidget);
  });
}
