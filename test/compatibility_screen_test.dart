import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifestream/core/theme_provider.dart';
import 'package:lifestream/features/compatibility/compatibility_screen.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('CompatibilityScreen renders without error',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ],
        child: const MaterialApp(
          home: CompatibilityScreen(),
        ),
      ),
    );
    expect(find.byType(CompatibilityScreen), findsOneWidget);
  });
}
