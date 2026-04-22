import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/main.dart';

void main() {
  testWidgets('THE TEN app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const TheTenApp());
    expect(find.byType(TheTenApp), findsOneWidget);
  });
}
