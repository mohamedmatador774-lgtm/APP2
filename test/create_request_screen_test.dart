import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifestream/features/requests/create_request_screen.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget buildTestApp() {
    return const MaterialApp(
      locale: Locale('ar'),
      supportedLocales: [Locale('ar')],
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: CreateRequestScreen(),
    );
  }

  testWidgets('CreateRequestScreen renders sections and handles UI interactions',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    // Header and banner
    expect(find.text('طلب استغاثة دم عاجل'), findsOneWidget);
    expect(find.text('نداء استغاثة طبي معتمد'), findsOneWidget);

    // Blood type selection updates info caption
    expect(find.text('O-'), findsOneWidget);
    await tester.tap(find.text('A+'));
    await tester.pumpAndSettle();
    expect(
      find.text('فصيلة A+ شائعة ومطلوبة لعمليات الجراحة والطوارئ'),
      findsOneWidget,
    );

    // Units stepper starts at 3 and clamps between 1 and 6
    expect(find.text('3'), findsOneWidget);
    await tester.ensureVisible(find.byIcon(Icons.add_rounded));
    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    expect(find.text('4'), findsOneWidget);

    await tester.ensureVisible(find.byIcon(Icons.remove_rounded));
    await tester.tap(find.byIcon(Icons.remove_rounded));
    await tester.pumpAndSettle();
    expect(find.text('3'), findsOneWidget);

    // Hospital picker opens modal bottom sheet and allows selecting a hospital
    await tester.ensureVisible(find.text('اختر المستشفى في نطاق أسوان...'));
    await tester.tap(find.text('اختر المستشفى في نطاق أسوان...'));
    await tester.pumpAndSettle();
    expect(find.text('اختر المستشفى أو بنك الدم'), findsOneWidget);

    await tester.tap(find.text('مستشفى أسوان الجامعي (طريق المطار)'));
    await tester.pumpAndSettle();
    expect(find.text('مستشفى أسوان الجامعي (طريق المطار)'), findsOneWidget);

    // Urgency level selection
    await tester.ensureVisible(find.text('عاجل خلال 24 ساعة'));
    await tester.tap(find.text('عاجل خلال 24 ساعة'));
    await tester.pumpAndSettle();

    // Fill contact fields and submit UI preview
    await tester.ensureVisible(
      find.widgetWithText(TextFormField, 'مثال: د. محمود أسواني أو محمد إبراهيم'),
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'مثال: د. محمود أسواني أو محمد إبراهيم'),
      'د. محمود أسواني',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, '01012345678'),
      '01012345678',
    );

    await tester.ensureVisible(find.text('نشر طلب الاستغاثة الفوري'));
    await tester.tap(find.text('نشر طلب الاستغاثة الفوري'));
    await tester.pumpAndSettle();

    expect(find.text('جاهز لنشر نداء الاستغاثة'), findsOneWidget);
  });
}
