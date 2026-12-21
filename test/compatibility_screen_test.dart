import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:lifestream/core/theme_provider.dart';
import 'package:lifestream/services/mock_data_service.dart';
import 'package:lifestream/features/compatibility/compatibility_screen.dart';

void main() {
  testWidgets('CompatibilityScreen renders without error', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => MockDataService()),
        ],
        child: const MaterialApp(
          home: CompatibilityScreen(),
        ),
      ),
    );
    expect(find.byType(CompatibilityScreen), findsOneWidget);
  });
}
