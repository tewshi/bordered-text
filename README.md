# BorderedText

[![pub package](https://img.shields.io/pub/v/bordered_text.svg)](https://pub.dev/packages/bordered_text)
[![CI](https://github.com/tewshi/bordered-text/actions/workflows/ci.yml/badge.svg)](https://github.com/tewshi/bordered-text/actions/workflows/ci.yml)

A Flutter widget that draws a stroke (outline) around the glyphs of a `Text` widget.

It is written in pure Dart with no dependencies, so it works on every platform Flutter supports.

<p>
  <img src="https://github.com/tewshi/bordered-text/blob/master/screenshots/sample2.png?raw=true" alt="The example app: a live playground and three stroke styles"/>
</p>

<p>
  <img src="https://github.com/tewshi/bordered-text/blob/master/screenshots/sample.png?raw=true" alt="Rich text and wrapping paragraphs with strokes"/>
</p>

These are taken from the [example app](example): a playground for trying every option, and a gallery of ready-made looks. The code for three of them is under [Recipes](#recipes).

## Installation

```bash
flutter pub add bordered_text
```

Requires Flutter 3.41.0 (Dart 3.11) or later.

## Usage

Wrap any `Text` in a `BorderedText`:

```dart
import 'package:bordered_text/bordered_text.dart';
import 'package:flutter/material.dart';

class Title extends StatelessWidget {
  const Title({super.key});

  @override
  Widget build(BuildContext context) {
    return const BorderedText(
      strokeWidth: 4.0,
      strokeColor: Colors.black,
      child: Text(
        'Bordered Text',
        style: TextStyle(color: Colors.white, fontSize: 32.0),
      ),
    );
  }
}
```

`Text.rich` works too, including spans with their own styles:

```dart
const BorderedText(
  strokeWidth: 3.0,
  strokeColor: Colors.deepPurple,
  child: Text.rich(
    TextSpan(
      text: 'Hello ',
      style: TextStyle(color: Colors.white),
      children: [
        TextSpan(
          text: 'world',
          style: TextStyle(color: Colors.yellow, fontWeight: FontWeight.bold),
        ),
      ],
    ),
  ),
)
```

## Recipes

The looks from the screenshots above.

**Caption** — readable on any background, with square corners:

```dart
const BorderedText(
  strokeWidth: 6.0,
  strokeColor: Colors.black,
  strokeJoin: StrokeJoin.miter,
  strokeMiterLimit: 2.0,
  child: Text(
    'WHEN THE BUILD PASSES',
    style: TextStyle(
      color: Colors.white,
      fontSize: 26.0,
      fontWeight: FontWeight.w900,
    ),
  ),
)
```

**Neon** — a dark fill, a bright stroke, and shadows for the glow:

```dart
const BorderedText(
  strokeWidth: 4.0,
  strokeColor: Color(0xFF39F6FF),
  child: Text(
    'Open late',
    style: TextStyle(
      color: Color(0xFF0B0B1A),
      fontSize: 40.0,
      fontWeight: FontWeight.bold,
      fontStyle: FontStyle.italic,
      shadows: [
        Shadow(color: Color(0xFF39F6FF), blurRadius: 18.0),
        Shadow(color: Color(0xFF2D6CDF), blurRadius: 36.0),
      ],
    ),
  ),
)
```

**Sticker** — a wide white stroke with a drop shadow:

```dart
const BorderedText(
  strokeWidth: 14.0,
  strokeColor: Colors.white,
  child: Text(
    'Yay!',
    style: TextStyle(
      color: Color(0xFFE5383B),
      fontSize: 52.0,
      fontWeight: FontWeight.w900,
      shadows: [
        Shadow(
          color: Color(0x55000000),
          offset: Offset(0.0, 4.0),
          blurRadius: 6.0,
        ),
      ],
    ),
  ),
)
```

## Properties

| Property        | Type                | Default                        | Description                                              |
| --------------- | ------------------- | ------------------------------ | -------------------------------------------------------- |
| `child`         | `Text`              | required                       | The text to draw a stroke around.                        |
| `strokeWidth`   | `double`            | `6.0`                          | Width of the stroke in logical pixels.                   |
| `strokeColor`   | `Color`             | `Color.fromRGBO(53, 0, 71, 1)` | Colour of the stroke.                                    |
| `strokeJoin`    | `StrokeJoin`        | `StrokeJoin.round`             | Shape of the corners. Use `StrokeJoin.miter` for sharp corners. |
| `strokeMiterLimit` | `double`         | `4.0`                          | How far a `StrokeJoin.miter` corner may extend before it is cut off flat. |
| `strokeCap`     | `StrokeCap`         | `StrokeCap.round`              | Shape of the ends of the stroke's line segments.         |
| `textAlignment` | `AlignmentGeometry` | `Alignment.center`             | How the stroke and the text are aligned to each other.   |

## Good to know

- **The visible border is about half of `strokeWidth`.** The stroke is centred on the outline of each glyph and the inner half is covered by the text itself.
- **Mitered corners can spike.** With `StrokeJoin.miter` and a wide stroke, pointed glyphs such as A, N and M grow long spikes. Set `strokeMiterLimit: 2.0` to keep right-angled corners sharp without them.
- **The stroke does not affect layout.** It extends past the text's bounds by half of `strokeWidth`, so add some padding if a wide stroke gets clipped or touches neighbouring widgets.
- **Accessibility and selection come from your `Text`.** The stroke is hidden from screen readers and from text selection, so the text is announced and copied once.
- **Shadows are cast by the stroke.** If the text style has `shadows`, they are drawn behind the stroke rather than on top of it.
- **Inline widgets** (`WidgetSpan`) inside `Text.rich` are built twice, once invisibly to keep the stroke aligned, so they should not use a `GlobalKey`.
- **Give the text a colour without transparency.** A translucent fill lets the inner half of the stroke show through.

## Example

The [example](example) app has two parts:

- **Playground** — a live preview with controls for the stroke width, the corner style, and the stroke and text colours.
- **Gallery** — the ready-made looks shown above: caption, neon, sticker, rich text and a wrapping paragraph.

It also has a light/dark toggle. Run it with:

```bash
cd example && flutter run
```

## License

See [LICENSE](LICENSE).
