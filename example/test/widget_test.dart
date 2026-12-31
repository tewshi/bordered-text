import 'package:bordered_text/bordered_text.dart';
import 'package:bordered_text_example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

BorderedText _preview(WidgetTester tester) {
  return tester.widget<BorderedText>(find.byKey(const Key('preview')));
}

void main() {
  testWidgets('shows the playground preview', (WidgetTester tester) async {
    await tester.pumpWidget(const ExampleApp());

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('preview')), findsOneWidget);
    // One Text for the stroke and one for the fill.
    expect(find.text('Hello, Flutter!'), findsNWidgets(2));
  });

  testWidgets('the slider changes the stroke width', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ExampleApp());
    expect(_preview(tester).strokeWidth, 8.0);

    await tester.tapAt(tester.getTopLeft(find.byType(Slider)));
    await tester.pump();

    expect(_preview(tester).strokeWidth, lessThan(8.0));
  });

  testWidgets('the corner buttons change the stroke join', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ExampleApp());
    expect(_preview(tester).strokeJoin, StrokeJoin.round);

    await tester.tap(find.text('Miter'));
    await tester.pump();

    expect(_preview(tester).strokeJoin, StrokeJoin.miter);
  });

  testWidgets('the toggle switches between light and dark mode', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ExampleApp());
    Brightness brightness() {
      return Theme.of(tester.element(find.byType(HomePage))).brightness;
    }

    final Brightness initial = brightness();
    await tester.tap(find.byKey(const Key('theme-toggle')));
    await tester.pumpAndSettle();
    expect(brightness(), isNot(initial));

    await tester.tap(find.byKey(const Key('theme-toggle')));
    await tester.pumpAndSettle();
    expect(brightness(), initial);
  });

  testWidgets('the gallery builds without errors', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(600.0, 2400.0);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ExampleApp());

    expect(tester.takeException(), isNull);
    expect(find.byType(BorderedText), findsNWidgets(6));
  });
}
