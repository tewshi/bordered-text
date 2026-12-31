import 'package:bordered_text/bordered_text.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const Color _white = Color(0xFFFFFFFF);
const Color _red = Color(0xFFFF0000);
const Color _blue = Color(0xFF0000FF);

Widget _wrap(Widget child) {
  return WidgetsApp(
    color: _white,
    builder: (BuildContext context, Widget? navigator) => Center(child: child),
  );
}

/// The two layers, in paint order: the stroke first, then the fill.
List<Text> _layers(WidgetTester tester) {
  return tester
      .widgetList<Text>(
        find.descendant(
          of: find.byType(BorderedText),
          matching: find.byType(Text),
        ),
      )
      .toList();
}

void main() {
  testWidgets('paints a stroke layer behind the text', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const BorderedText(
          strokeWidth: 3.0,
          strokeColor: _red,
          strokeCap: StrokeCap.square,
          strokeJoin: StrokeJoin.miter,
          strokeMiterLimit: 2.0,
          child: Text('M', style: TextStyle(color: _white)),
        ),
      ),
    );

    expect(find.text('M'), findsNWidgets(2));

    final List<Text> layers = _layers(tester);
    final Paint paint = layers.first.style!.foreground!;
    expect(paint.style, PaintingStyle.stroke);
    expect(paint.strokeWidth, 3.0);
    expect(paint.color, isSameColorAs(_red));
    expect(paint.strokeCap, StrokeCap.square);
    expect(paint.strokeJoin, StrokeJoin.miter);
    // Paint.strokeMiterLimit is not asserted here: the engine's getter returns
    // the value offset by the default, so it does not round-trip.
    expect(layers.first.style!.color, isNull);

    expect(layers.last.style!.color, _white);
    expect(layers.last.style!.foreground, isNull);
  });

  testWidgets('uses the given child unchanged as the fill layer', (
    WidgetTester tester,
  ) async {
    const Text child = Text('M', key: Key('fill'));
    await tester.pumpWidget(_wrap(const BorderedText(child: child)));

    expect(_layers(tester).last, same(child));
    expect(find.byKey(const Key('fill')), findsOneWidget);
  });

  testWidgets('works when the text has no style', (WidgetTester tester) async {
    await tester.pumpWidget(_wrap(const BorderedText(child: Text('M'))));

    expect(tester.takeException(), isNull);
    expect(_layers(tester).first.style!.foreground, isNotNull);
  });

  testWidgets('stroke and fill layers have the same size', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const SizedBox(
          width: 120.0,
          child: BorderedText(
            child: Text(
              'A fairly long piece of text that has to wrap',
              style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );

    final List<Size> sizes = tester
        .renderObjectList<RenderParagraph>(
          find.descendant(
            of: find.byType(BorderedText),
            matching: find.byType(RichText),
          ),
        )
        .map((RenderParagraph paragraph) => paragraph.size)
        .toList();
    expect(sizes, hasLength(2));
    expect(sizes.first, sizes.last);
  });

  testWidgets('forwards layout properties to the stroke layer', (
    WidgetTester tester,
  ) async {
    const StrutStyle strutStyle = StrutStyle(fontSize: 30.0);
    const TextHeightBehavior textHeightBehavior = TextHeightBehavior(
      applyHeightToFirstAscent: false,
    );
    await tester.pumpWidget(
      _wrap(
        const BorderedText(
          child: Text(
            'M',
            strutStyle: strutStyle,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            locale: Locale('ar'),
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            textScaler: TextScaler.linear(2.0),
            maxLines: 2,
            textWidthBasis: TextWidthBasis.longestLine,
            textHeightBehavior: textHeightBehavior,
          ),
        ),
      ),
    );

    final Text stroke = _layers(tester).first;
    expect(stroke.strutStyle, strutStyle);
    expect(stroke.textAlign, TextAlign.right);
    expect(stroke.textDirection, TextDirection.rtl);
    expect(stroke.locale, const Locale('ar'));
    expect(stroke.softWrap, isFalse);
    expect(stroke.overflow, TextOverflow.ellipsis);
    expect(stroke.textScaler, const TextScaler.linear(2.0));
    expect(stroke.maxLines, 2);
    expect(stroke.textWidthBasis, TextWidthBasis.longestLine);
    expect(stroke.textHeightBehavior, textHeightBehavior);
  });

  testWidgets('supports Text.rich', (WidgetTester tester) async {
    final TapGestureRecognizer recognizer = TapGestureRecognizer();
    addTearDown(recognizer.dispose);

    await tester.pumpWidget(
      _wrap(
        BorderedText(
          strokeColor: _red,
          child: Text.rich(
            TextSpan(
              text: 'Hello ',
              children: <InlineSpan>[
                TextSpan(
                  text: 'world',
                  style: const TextStyle(color: _blue),
                  recognizer: recognizer,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Hello world', findRichText: true), findsNWidgets(2));

    final List<Text> layers = _layers(tester);
    final TextSpan strokeRoot = layers.first.textSpan! as TextSpan;
    final TextSpan strokeChild = strokeRoot.children!.single as TextSpan;
    expect(strokeChild.style!.foreground!.color, isSameColorAs(_red));
    expect(strokeChild.style!.color, isNull);
    expect(strokeChild.recognizer, isNull);

    final TextSpan fillRoot = layers.last.textSpan! as TextSpan;
    final TextSpan fillChild = fillRoot.children!.single as TextSpan;
    expect(fillChild.style!.color, _blue);
    expect(fillChild.recognizer, same(recognizer));
  });

  testWidgets('inline widgets are hidden in the stroke layer', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const BorderedText(
          child: Text.rich(
            TextSpan(
              text: 'Star ',
              children: <InlineSpan>[
                WidgetSpan(
                  child: SizedBox.square(key: Key('inline'), dimension: 24.0),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('inline')), findsNWidgets(2));

    final Finder hidden = find.ancestor(
      of: find.byKey(const Key('inline')),
      matching: find.byType(Visibility),
    );
    expect(hidden, findsOneWidget);
    expect(tester.widget<Visibility>(hidden).visible, isFalse);
  });

  testWidgets('announces the text once to assistive technologies', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _wrap(const BorderedText(child: Text('Accessible'))),
    );

    expect(find.bySemanticsLabel('Accessible'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('the stroke layer is not selectable', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        Overlay(
          initialEntries: <OverlayEntry>[
            OverlayEntry(
              builder: (BuildContext context) => SelectableRegion(
                selectionControls: emptyTextSelectionControls,
                child: const BorderedText(child: Text('Select me')),
              ),
            ),
          ],
        ),
      ),
    );

    final List<RenderParagraph> paragraphs = tester
        .renderObjectList<RenderParagraph>(
          find.descendant(
            of: find.byType(BorderedText),
            matching: find.byType(RichText),
          ),
        )
        .toList();
    expect(paragraphs, hasLength(2));
    expect(paragraphs.first.registrar, isNull);
    expect(paragraphs.last.registrar, isNotNull);
  });

  testWidgets('shadows are cast by the stroke, not painted over it', (
    WidgetTester tester,
  ) async {
    const List<Shadow> shadows = <Shadow>[
      Shadow(offset: Offset(2.0, 2.0), blurRadius: 4.0),
    ];
    await tester.pumpWidget(
      _wrap(
        const BorderedText(
          child: Text(
            'M',
            key: Key('fill'),
            style: TextStyle(color: _white, shadows: shadows),
          ),
        ),
      ),
    );

    final List<Text> layers = _layers(tester);
    expect(layers.first.style!.shadows, shadows);
    expect(layers.last.style!.shadows, isEmpty);
    expect(layers.last.style!.color, _white);
    expect(layers.last.key, const Key('fill'));
  });

  testWidgets('shadows inherited from DefaultTextStyle are handled too', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const DefaultTextStyle(
          style: TextStyle(shadows: <Shadow>[Shadow(offset: Offset(2.0, 2.0))]),
          child: BorderedText(child: Text('M')),
        ),
      ),
    );

    expect(_layers(tester).last.style!.shadows, isEmpty);
  });

  test('rejects a negative stroke width', () {
    double strokeWidth = -1.0;
    expect(
      () => BorderedText(strokeWidth: strokeWidth, child: const Text('M')),
      throwsAssertionError,
    );
  });

  testWidgets('describes itself in diagnostics', (WidgetTester tester) async {
    final DiagnosticPropertiesBuilder builder = DiagnosticPropertiesBuilder();
    const BorderedText(
      strokeWidth: 2.0,
      child: Text('M'),
    ).debugFillProperties(builder);

    final List<String> description = builder.properties
        .where((DiagnosticsNode node) => !node.isFiltered(DiagnosticLevel.info))
        .map((DiagnosticsNode node) => node.toString())
        .toList();
    expect(description, contains('strokeWidth: 2.0'));
  });
}
