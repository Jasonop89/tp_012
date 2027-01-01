import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tp_012/data/cv_data.dart';
import 'package:tp_012/main.dart';

void main() {
  testWidgets('Portfolio renders core CV content and interactions', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PortfolioApp());
    await tester.pump(const Duration(milliseconds: 700));

    // Header & Hero
    expect(find.text(ProfileData.name), findsWidgets);
    expect(find.text(ProfileData.targetTitle), findsOneWidget);
    expect(find.text(ProfileData.university), findsOneWidget);

    // Selected Projects appear
    expect(find.text('ESPHome IR Climate Controller'), findsOneWidget);
    expect(find.text('Modular MATLAB ADC Simulator'), findsOneWidget);
    expect(
      find.text('NeuroDAQ / BCI Architecture Exploration'),
      findsOneWidget,
    );

    // Toggle dark/light theme
    final themeBtn = find.byIcon(Icons.light_mode_outlined);
    expect(themeBtn, findsOneWidget);
    await tester.tap(themeBtn);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);

    // Open project detail dialog (scroll clear of sticky top nav bar)
    await tester.ensureVisible(find.text('ESPHome IR Climate Controller'));
    await Scrollable.ensureVisible(
      tester.element(find.text('ESPHome IR Climate Controller')),
      alignment: 0.4,
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('ESPHome IR Climate Controller'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('SYSTEM ARCHITECTURE'), findsOneWidget);

    // Close dialog
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('SYSTEM ARCHITECTURE'), findsNothing);

    // Switch coursework tab to Y3 completed
    await Scrollable.ensureVisible(
      tester.element(find.text('Completed Core Coursework (Y3)')),
      alignment: 0.4,
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Completed Core Coursework (Y3)'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Electromagnetic Fields & Waves'), findsOneWidget);

    // Filter skills
    await Scrollable.ensureVisible(
      tester.element(find.text('Embedded & Hardware')),
      alignment: 0.4,
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Embedded & Hardware'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('EMBEDDED & HARDWARE'), findsOneWidget);
    expect(find.text('ESP32-C6 DevKitC-1'), findsAtLeastNWidgets(1));
  });

  testWidgets('Portfolio renders cleanly on narrow mobile viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PortfolioApp());
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text(ProfileData.name), findsWidgets);
    expect(find.byIcon(Icons.menu_rounded), findsOneWidget);
    final err = tester.takeException();
    expect(err, isNull, reason: err?.toString());
  });
}
