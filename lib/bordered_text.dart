/// A widget that draws a stroke (border) around the glyphs of a [Text].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Draws a stroke (border) around the glyphs of a [Text] widget.
///
/// The stroke is painted behind [child], so the text keeps its own fill colour
/// and the stroke shows around the outside of each glyph. Because half of the
/// stroke is hidden behind the fill, the visible border is roughly half of
/// [strokeWidth].
///
/// ```dart
/// BorderedText(
///   strokeWidth: 4.0,
///   strokeColor: Colors.black,
///   child: Text(
///     'Bordered Text',
///     style: TextStyle(color: Colors.white, fontSize: 32.0),
///   ),
/// )
/// ```
///
/// Both [Text.new] and [Text.rich] children are supported:
///
/// ```dart
/// BorderedText(
///   strokeWidth: 3.0,
///   child: Text.rich(
///     TextSpan(
///       text: 'Hello ',
///       children: [
///         TextSpan(
///           text: 'world',
///           style: TextStyle(fontWeight: FontWeight.bold),
///         ),
///       ],
///     ),
///   ),
/// )
/// ```
///
/// The stroke layer is purely decorative: it is hidden from assistive
/// technologies, does not take part in text selection and does not respond to
/// gestures. Semantics, selection and gesture recognizers all come from
/// [child].
///
/// The stroke does not affect layout. It extends outside the text's bounds by
/// half of [strokeWidth], so add padding around the widget if a wide stroke
/// would otherwise be clipped or overlap its neighbours.
class BorderedText extends StatelessWidget {
  /// Creates a widget that draws a stroke around the glyphs of [child].
  const BorderedText({
    super.key,
    required this.child,
    this.strokeCap = StrokeCap.round,
    this.strokeJoin = StrokeJoin.round,
    this.strokeMiterLimit = 4.0,
    this.strokeWidth = 6.0,
    this.strokeColor = const Color.fromRGBO(53, 0, 71, 1),
    this.textAlignment = Alignment.center,
  }) : assert(strokeWidth >= 0.0, 'strokeWidth must not be negative'),
       assert(strokeMiterLimit >= 0.0, 'strokeMiterLimit must not be negative');

  /// The shape drawn at the ends of the stroke's line segments.
  ///
  /// Defaults to [StrokeCap.round].
  final StrokeCap strokeCap;

  /// The shape drawn where the stroke's line segments meet.
  ///
  /// Defaults to [StrokeJoin.round], which gives smooth corners. Use
  /// [StrokeJoin.miter] for sharp corners, together with a low
  /// [strokeMiterLimit] to avoid spikes on pointed glyphs.
  final StrokeJoin strokeJoin;

  /// How far a [StrokeJoin.miter] corner may extend before it is cut off flat.
  ///
  /// Only used when [strokeJoin] is [StrokeJoin.miter]. The sharper the angle
  /// of a corner, the further its mitered point sticks out, which shows up as
  /// spikes on pointed glyphs such as "A", "N" or "M" when the stroke is wide.
  /// A lower limit bevels those corners instead: a value of `2.0` keeps
  /// right-angled corners sharp while removing the spikes.
  ///
  /// Defaults to `4.0`, the default of [Paint.strokeMiterLimit]. Must not be
  /// negative.
  final double strokeMiterLimit;

  /// The width of the stroke, in logical pixels.
  ///
  /// The stroke is centred on the outline of each glyph and the inner half is
  /// covered by the text itself, so the visible border is roughly half of this
  /// value. Must not be negative.
  final double strokeWidth;

  /// The colour of the stroke.
  final Color strokeColor;

  /// The [Text] widget to draw a stroke around.
  ///
  /// May be created with either [Text.new] or [Text.rich].
  final Text child;

  /// How the stroke and the text are aligned relative to each other.
  ///
  /// Both layers are laid out identically, so this rarely needs changing.
  final AlignmentGeometry textAlignment;

  @override
  Widget build(BuildContext context) {
    final Paint strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = strokeCap
      ..strokeJoin = strokeJoin
      ..strokeMiterLimit = strokeMiterLimit
      ..strokeWidth = strokeWidth
      ..color = strokeColor;

    final TextStyle? style = child.style;
    final InlineSpan? span = child.textSpan;

    final Widget stroke = _copyText(
      child,
      style: _strokeStyle(style ?? const TextStyle(), strokePaint),
      textSpan: span == null ? null : _strokeSpan(span, strokePaint),
    );

    // A shadow on the text would be painted on top of the stroke. The stroke
    // layer already casts the shadow, so drop it from the fill layer.
    final TextStyle effectiveStyle = style == null || style.inherit
        ? DefaultTextStyle.of(context).style.merge(style)
        : style;
    final bool hasShadows =
        _hasShadows(effectiveStyle) || (span != null && _spanHasShadows(span));
    final Widget fill = hasShadows
        ? _copyText(
            child,
            key: child.key,
            style: _withoutShadows(style ?? const TextStyle()),
            textSpan: span == null ? null : _spanWithoutShadows(span),
          )
        : child;

    return Stack(
      alignment: textAlignment,
      textDirection: child.textDirection,
      children: <Widget>[
        ExcludeSemantics(child: SelectionContainer.disabled(child: stroke)),
        fill,
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('strokeWidth', strokeWidth, defaultValue: 6.0))
      ..add(ColorProperty('strokeColor', strokeColor))
      ..add(
        EnumProperty<StrokeCap>(
          'strokeCap',
          strokeCap,
          defaultValue: StrokeCap.round,
        ),
      )
      ..add(
        EnumProperty<StrokeJoin>(
          'strokeJoin',
          strokeJoin,
          defaultValue: StrokeJoin.round,
        ),
      )
      ..add(
        DoubleProperty('strokeMiterLimit', strokeMiterLimit, defaultValue: 4.0),
      )
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'textAlignment',
          textAlignment,
          defaultValue: Alignment.center,
        ),
      );
  }
}

/// Rebuilds [source] with a different [style] (and, for [Text.rich], a
/// different [textSpan]) while keeping everything that affects layout, so the
/// copy lines up with the original glyph for glyph.
Text _copyText(
  Text source, {
  Key? key,
  required TextStyle style,
  InlineSpan? textSpan,
}) {
  // Still honoured by Text for apps that have not migrated to textScaler.
  // ignore: deprecated_member_use
  final double? textScaleFactor = source.textScaleFactor;
  final TextScaler? textScaler =
      source.textScaler ??
      (textScaleFactor == null ? null : TextScaler.linear(textScaleFactor));

  if (textSpan != null) {
    return Text.rich(
      textSpan,
      key: key,
      style: style,
      strutStyle: source.strutStyle,
      textAlign: source.textAlign,
      textDirection: source.textDirection,
      locale: source.locale,
      softWrap: source.softWrap,
      overflow: source.overflow,
      textScaler: textScaler,
      maxLines: source.maxLines,
      semanticsLabel: source.semanticsLabel,
      semanticsIdentifier: source.semanticsIdentifier,
      textWidthBasis: source.textWidthBasis,
      textHeightBehavior: source.textHeightBehavior,
      selectionColor: source.selectionColor,
    );
  }
  return Text(
    source.data!,
    key: key,
    style: style,
    strutStyle: source.strutStyle,
    textAlign: source.textAlign,
    textDirection: source.textDirection,
    locale: source.locale,
    softWrap: source.softWrap,
    overflow: source.overflow,
    textScaler: textScaler,
    maxLines: source.maxLines,
    semanticsLabel: source.semanticsLabel,
    semanticsIdentifier: source.semanticsIdentifier,
    textWidthBasis: source.textWidthBasis,
    textHeightBehavior: source.textHeightBehavior,
    selectionColor: source.selectionColor,
  );
}

TextStyle _strokeStyle(TextStyle style, Paint strokePaint) {
  // Setting a foreground clears the colour, as the two are mutually exclusive.
  return style.copyWith(foreground: strokePaint);
}

/// Returns a copy of [span] that paints with [strokePaint] and is inert:
/// gesture recognizers and mouse callbacks are dropped, and inline widgets
/// keep their size but are not painted or interactive.
InlineSpan _strokeSpan(InlineSpan span, Paint strokePaint) {
  if (span is TextSpan) {
    final TextStyle? style = span.style;
    return TextSpan(
      text: span.text,
      children: span.children
          ?.map((InlineSpan child) => _strokeSpan(child, strokePaint))
          .toList(growable: false),
      style: style == null ? null : _strokeStyle(style, strokePaint),
      locale: span.locale,
      spellOut: span.spellOut,
    );
  }
  if (span is WidgetSpan) {
    return WidgetSpan(
      alignment: span.alignment,
      baseline: span.baseline,
      style: span.style,
      child: Visibility(
        visible: false,
        maintainSize: true,
        maintainAnimation: true,
        maintainState: true,
        child: span.child,
      ),
    );
  }
  return span;
}

bool _hasShadows(TextStyle? style) => style?.shadows?.isNotEmpty ?? false;

bool _spanHasShadows(InlineSpan span) {
  if (_hasShadows(span.style)) {
    return true;
  }
  if (span is TextSpan) {
    return span.children?.any(_spanHasShadows) ?? false;
  }
  return false;
}

TextStyle _withoutShadows(TextStyle style) {
  return style.copyWith(shadows: const <Shadow>[]);
}

/// Returns a copy of [span] with shadows removed from every nested style.
/// Everything else, including gesture recognizers, is preserved.
InlineSpan _spanWithoutShadows(InlineSpan span) {
  if (span is! TextSpan) {
    return span;
  }
  final TextStyle? style = span.style;
  return TextSpan(
    text: span.text,
    children: span.children?.map(_spanWithoutShadows).toList(growable: false),
    style: style == null || style.shadows == null
        ? style
        : _withoutShadows(style),
    recognizer: span.recognizer,
    mouseCursor: span.mouseCursor,
    onEnter: span.onEnter,
    onExit: span.onExit,
    semanticsLabel: span.semanticsLabel,
    semanticsIdentifier: span.semanticsIdentifier,
    locale: span.locale,
    spellOut: span.spellOut,
  );
}
