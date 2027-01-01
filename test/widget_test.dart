import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tp_012/main.dart';
import 'package:tp_012/widgets/scroll_frame_background.dart';

void main() {
  testWidgets('Portfolio renders sections, new hardware showcase, and footer', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PortfolioApp());
    await tester.pump();

    expect(find.byType(ScrollFrameBackground), findsOneWidget);
    expect(find.text("Hey, I'm a"), findsOneWidget);
    expect(find.text('Behind the Builds'), findsOneWidget);
    expect(find.text('ESPHome IR Climate Controller'), findsOneWidget);
    expect(find.text('Embedded Hardware'), findsOneWidget);
    expect(find.text('RF & Signal Labs'), findsOneWidget);
    expect(find.text('Linux & Systems'), findsOneWidget);
    expect(find.text('Reach Out'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(Image), findsNWidgets(3));

    // Open and close project modal
    await Scrollable.ensureVisible(
      tester.element(find.text('ESPHome IR Climate Controller')),
      alignment: 0.4,
    );
    await tester.pump();
    await tester.tap(find.text('ESPHome IR Climate Controller'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byIcon(Icons.close_rounded), findsNothing);

    expect(tester.takeException(), isNull);
  });

  testWidgets('Portfolio renders cleanly on 390px mobile viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PortfolioApp());
    await tester.pump();

    expect(find.text("Hey, I'm a"), findsOneWidget);
    expect(find.byIcon(Icons.menu_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
