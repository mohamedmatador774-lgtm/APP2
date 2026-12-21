import 'package:flutter_test/flutter_test.dart';
import 'package:lifestream/main.dart';

void main() {
  testWidgets('LifeStreamApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const LifeStreamApp());
    expect(find.byType(LifeStreamApp), findsOneWidget);
  });
}
