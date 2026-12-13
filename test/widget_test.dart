// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_run_tracker_app/views/show_all_run_ui.dart';
import 'package:flutter_run_tracker_app/views/splash_screen_ui.dart';

void main() {
  testWidgets('shows the run tracker splash screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SplashScreenUi()),
    );

    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Run Tracker'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('@ 2026 RUN TRACKER'), findsOneWidget);
    expect(find.text('Created by Ninnin SAU TEAM'), findsOneWidget);
  });

  testWidgets('replaces splash with the run list after 3 seconds', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: SplashScreenUi()),
    );

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.byType(ShowAllRunUi), findsOneWidget);
    expect(find.byType(SplashScreenUi), findsNothing);

    expect(Navigator.of(tester.element(find.byType(ShowAllRunUi))).canPop(),
        isFalse);
  });

  testWidgets('validates, resets, saves, edits and deletes a run',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ShowAllRunUi()));
    await tester.pumpAndSettle();
    Future<void> tap(String label) async {
      final target = find.text(label);
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap('เพิ่มการวิ่ง');
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.first, 'Park');
    await tap('ยกเลิก');
    expect(find.text('Park'), findsNothing);
    await tester.enterText(fields.first, 'Park');
    await tester.enterText(fields.at(1), 'Friends');
    await tester.enterText(fields.last, '5.5');
    await tap('บันทึก');
    expect(find.text('กรอกจำนวนเต็มบวก เช่น 5'), findsOneWidget);
    await tester.enterText(fields.last, '5');
    await tap('บันทึก');
    expect(find.text('5 กม.  •  Friends'), findsOneWidget);
    await tap('Park');
    expect(find.text('Friends'), findsOneWidget);
    await tester.enterText(fields.first, 'Stadium');
    await tap('บันทึกแก้ไข');
    expect(find.text('Park'), findsNothing);
    await tap('Stadium');
    await tap('ลบข้อมูล');
    await tap('ยกเลิก');
    expect(find.text('Stadium'), findsOneWidget);
    await tap('ลบข้อมูล');
    await tap('ยืนยันการลบ');
    expect(find.text('Stadium'), findsNothing);
    expect(find.byType(ShowAllRunUi), findsOneWidget);
  });
}
