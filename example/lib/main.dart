import 'package:bordered_text/bordered_text.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  // Follows the device until the toggle is used.
  ThemeMode _themeMode = ThemeMode.system;

  static ThemeData _theme(Brightness brightness) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF6750A4),
        brightness: brightness,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BorderedText',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: _themeMode,
      home: HomePage(
        onThemeModeChanged: (ThemeMode mode) {
          setState(() => _themeMode = mode);
        },
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.onThemeModeChanged});

  /// Called when the light/dark toggle is pressed.
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final bool isDark = theme.brightness == Brightness.dark;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560.0),
            child: ListView(
              padding: const EdgeInsets.all(20.0),
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'BorderedText',
                        style: textTheme.headlineMedium,
                      ),
                    ),
                    IconButton.filledTonal(
                      key: const Key('theme-toggle'),
                      tooltip: isDark
                          ? 'Switch to light mode'
                          : 'Switch to dark mode',
                      icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                      onPressed: () {
                        onThemeModeChanged(
                          isDark ? ThemeMode.light : ThemeMode.dark,
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 4.0),
                Text(
                  'A stroke around any Text widget.',
                  style: textTheme.bodyLarge,
                ),
                const SizedBox(height: 20.0),
                const Playground(),
                const SizedBox(height: 28.0),
                Text('Gallery', style: textTheme.titleLarge),
                const SizedBox(height: 12.0),
                const Gallery(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A live preview with controls for every stroke option.
class Playground extends StatefulWidget {
  const Playground({super.key});

  @override
  State<Playground> createState() => _PlaygroundState();
}

class _PlaygroundState extends State<Playground> {
  static const List<Color> _strokeColors = <Color>[
    Color(0xFF1B1B1F),
    Color(0xFFFFFFFF),
    Color(0xFFE5383B),
    Color(0xFF2D6CDF),
    Color(0xFF2A9D5C),
    Color(0xFF7B2CBF),
  ];

  static const List<Color> _fillColors = <Color>[
    Color(0xFFFFFFFF),
    Color(0xFFFFC300),
    Color(0xFFFF7AA2),
    Color(0xFF7FDBFF),
    Color(0xFF1B1B1F),
  ];

  double _strokeWidth = 8.0;
  StrokeJoin _strokeJoin = StrokeJoin.round;
  Color _strokeColor = _strokeColors.first;
  Color _fillColor = _fillColors.first;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            height: 180.0,
            alignment: Alignment.center,
            padding: const EdgeInsets.all(16.0),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[Color(0xFFFF9A62), Color(0xFFE0478C)],
              ),
            ),
            child: BorderedText(
              key: const Key('preview'),
              strokeWidth: _strokeWidth,
              strokeColor: _strokeColor,
              strokeJoin: _strokeJoin,
              // Keeps mitered corners square without spikes on A, N or M.
              strokeMiterLimit: 2.0,
              child: Text(
                'Hello, Flutter!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _fillColor,
                  fontSize: 44.0,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8.0,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text('Stroke width', style: theme.textTheme.labelLarge),
                    const Spacer(),
                    Text(
                      _strokeWidth.toStringAsFixed(0),
                      style: theme.textTheme.labelLarge,
                    ),
                  ],
                ),
                Slider(
                  value: _strokeWidth,
                  max: 16.0,
                  divisions: 16,
                  label: _strokeWidth.toStringAsFixed(0),
                  padding: EdgeInsets.zero,
                  onChanged: (double value) {
                    setState(() => _strokeWidth = value);
                  },
                ),
                Text('Corners', style: theme.textTheme.labelLarge),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<StrokeJoin>(
                    showSelectedIcon: false,
                    segments: const <ButtonSegment<StrokeJoin>>[
                      ButtonSegment<StrokeJoin>(
                        value: StrokeJoin.round,
                        label: Text('Round'),
                      ),
                      ButtonSegment<StrokeJoin>(
                        value: StrokeJoin.miter,
                        label: Text('Miter'),
                      ),
                      ButtonSegment<StrokeJoin>(
                        value: StrokeJoin.bevel,
                        label: Text('Bevel'),
                      ),
                    ],
                    selected: <StrokeJoin>{_strokeJoin},
                    onSelectionChanged: (Set<StrokeJoin> selection) {
                      setState(() => _strokeJoin = selection.single);
                    },
                  ),
                ),
                const SizedBox(height: 4.0),
                Text('Stroke colour', style: theme.textTheme.labelLarge),
                _Swatches(
                  colors: _strokeColors,
                  selected: _strokeColor,
                  onSelected: (Color color) {
                    setState(() => _strokeColor = color);
                  },
                ),
                const SizedBox(height: 4.0),
                Text('Text colour', style: theme.textTheme.labelLarge),
                _Swatches(
                  colors: _fillColors,
                  selected: _fillColor,
                  onSelected: (Color color) {
                    setState(() => _fillColor = color);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Swatches extends StatelessWidget {
  const _Swatches({
    required this.colors,
    required this.selected,
    required this.onSelected,
  });

  final List<Color> colors;
  final Color selected;
  final ValueChanged<Color> onSelected;

  @override
  Widget build(BuildContext context) {
    final Color outline = Theme.of(context).colorScheme.outline;
    return Wrap(
      spacing: 10.0,
      runSpacing: 10.0,
      children: <Widget>[
        for (final Color color in colors)
          Semantics(
            button: true,
            selected: color == selected,
            child: InkResponse(
              onTap: () => onSelected(color),
              radius: 24.0,
              child: Container(
                width: 36.0,
                height: 36.0,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: outline),
                ),
                child: color == selected
                    ? Icon(
                        Icons.check,
                        size: 20.0,
                        color: color.computeLuminance() > 0.5
                            ? Colors.black
                            : Colors.white,
                      )
                    : null,
              ),
            ),
          ),
      ],
    );
  }
}

/// A few ready-made looks, each showing a different feature.
class Gallery extends StatelessWidget {
  const Gallery({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      spacing: 12.0,
      children: <Widget>[
        _Tile(
          label: 'Caption',
          note: 'Readable on any background',
          colors: <Color>[Color(0xFF355C7D), Color(0xFFC06C84)],
          child: BorderedText(
            strokeWidth: 6.0,
            strokeColor: Colors.black,
            strokeJoin: StrokeJoin.miter,
            strokeMiterLimit: 2.0,
            child: Text(
              'WHEN THE BUILD PASSES',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 26.0,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
        _Tile(
          label: 'Neon',
          note: 'Shadows are cast by the stroke',
          colors: <Color>[Color(0xFF0B0B1A), Color(0xFF1A1033)],
          child: BorderedText(
            strokeWidth: 4.0,
            strokeColor: Color(0xFF39F6FF),
            child: Text(
              'Open late',
              style: TextStyle(
                color: Color(0xFF0B0B1A),
                fontSize: 40.0,
                fontWeight: FontWeight.bold,
                fontStyle: FontStyle.italic,
                shadows: <Shadow>[
                  Shadow(color: Color(0xFF39F6FF), blurRadius: 18.0),
                  Shadow(color: Color(0xFF2D6CDF), blurRadius: 36.0),
                ],
              ),
            ),
          ),
        ),
        _Tile(
          label: 'Sticker',
          note: 'A wide stroke with a drop shadow',
          colors: <Color>[Color(0xFFFFE29A), Color(0xFFFFA99F)],
          child: BorderedText(
            strokeWidth: 14.0,
            strokeColor: Colors.white,
            child: Text(
              'Yay!',
              style: TextStyle(
                color: Color(0xFFE5383B),
                fontSize: 52.0,
                fontWeight: FontWeight.w900,
                shadows: <Shadow>[
                  Shadow(
                    color: Color(0x55000000),
                    offset: Offset(0.0, 4.0),
                    blurRadius: 6.0,
                  ),
                ],
              ),
            ),
          ),
        ),
        _Tile(
          label: 'Rich text',
          note: 'Text.rich with differently styled spans',
          colors: <Color>[Color(0xFF134E5E), Color(0xFF71B280)],
          child: BorderedText(
            strokeWidth: 5.0,
            strokeColor: Color(0xFF0B2B33),
            child: Text.rich(
              TextSpan(
                text: 'Mix ',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30.0,
                  fontWeight: FontWeight.bold,
                ),
                children: <InlineSpan>[
                  TextSpan(
                    text: 'colours',
                    style: TextStyle(color: Color(0xFFFFC300)),
                  ),
                  TextSpan(text: ' and '),
                  TextSpan(
                    text: 'styles',
                    style: TextStyle(
                      color: Color(0xFFFF7AA2),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        _Tile(
          label: 'Paragraph',
          note: 'The stroke wraps with the text',
          colors: <Color>[Color(0xFF41295A), Color(0xFF2F0743)],
          child: BorderedText(
            strokeWidth: 3.0,
            strokeColor: Color(0xFF9D4EDD),
            child: Text(
              'Long text wraps onto several lines, and the stroke follows '
              'every line exactly.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 20.0),
            ),
          ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.label,
    required this.note,
    required this.colors,
    required this.child,
  });

  final String label;
  final String note;
  final List<Color> colors;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            constraints: const BoxConstraints(minHeight: 120.0),
            alignment: Alignment.center,
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: colors,
              ),
            ),
            child: child,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 12.0,
            ),
            child: Row(
              children: <Widget>[
                Text(label, style: theme.textTheme.titleSmall),
                const SizedBox(width: 12.0),
                Expanded(
                  child: Text(
                    note,
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
