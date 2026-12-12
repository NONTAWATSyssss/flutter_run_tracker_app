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

  testWidgets('opens the run list after 3 seconds and can return to splash', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: SplashScreenUi()),
    );

    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(ShowAllRunUi), findsOneWidget);
    expect(find.byType(SplashScreenUi), findsNothing);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(SplashScreenUi), findsOneWidget);
    expect(find.byType(ShowAllRunUi), findsNothing);
  });
}
