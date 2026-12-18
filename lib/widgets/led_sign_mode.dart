import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Dot-matrix scrolling LED sign mode inspired by classic LED boards.
class LedSignMode extends StatefulWidget {
  const LedSignMode({super.key});

  @override
  State<LedSignMode> createState() => _LedSignModeState();
}

class _LedSignModeState extends State<LedSignMode>
    with SingleTickerProviderStateMixin {
  static const String _defaultText = '@by4k.app';

  late final TextEditingController _textController;
  late final Ticker _ticker;

  String _message = _defaultText;
  double _speed = 110.0; // pixels per second
  double _sizePercent = 100.0; // 50% to 200%
  double _scrollOffset = 0.0;
  Duration _lastElapsed = Duration.zero;
  double _textWidth = 0.0;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: _defaultText);
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _lastElapsed).inMicroseconds / 1000000.0;
    _lastElapsed = elapsed;
    if (dt <= 0 || dt > 0.2) return;

    setState(() {
      _scrollOffset += _speed * dt;
      final loopWidth = _textWidth + 120.0;
      if (loopWidth > 0 && _scrollOffset >= loopWidth) {
        _scrollOffset -= loopWidth;
      }
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    _textController.dispose();
    super.dispose();
  }

  TextStyle _ledTextStyle() {
    final fontSize = 110.0 * (_sizePercent / 100.0);
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w900,
      color: const Color(0xFFFFEA00),
      letterSpacing: 4,
      height: 1.0,
      shadows: const [
        Shadow(color: Color(0xFFFFD600), blurRadius: 14),
      ],
    );
  }

  void _measureText(TextStyle style) {
    final display = _message.trim().isEmpty ? _defaultText : _message;
    final painter = TextPainter(
      text: TextSpan(text: display, style: style),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout();
    _textWidth = painter.width;
  }

  @override
  Widget build(BuildContext context) {
    final style = _ledTextStyle();
    _measureText(style);
    final display = _message.trim().isEmpty ? _defaultText : _message;
    final loopWidth = _textWidth + 120.0;

    return Container(
      color: Colors.black,
      child: Column(
        children: [
          // LED Dot-Matrix Board
          Expanded(
            child: ClipRect(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final boardWidth = constraints.maxWidth;
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        // Unlit LED grid dots background
                        const RepaintBoundary(
                          child: CustomPaint(
                            painter: _LedUnlitGridPainter(spacing: 8.0),
                          ),
                        ),
                        // Scrolling glowing text
                        Center(
                          child: SizedBox(
                            height: style.fontSize! * 1.25,
                            width: boardWidth,
                            child: Stack(
                              clipBehavior: Clip.hardEdge,
                              children: [
                                for (var i = 0; i < 3; i++)
                                  Positioned(
                                    left: boardWidth -
                                        _scrollOffset +
                                        (i * loopWidth),
                                    top: 0,
                                    bottom: 0,
                                    child: Center(
                                      child: Text(
                                        display,
                                        maxLines: 1,
                                        softWrap: false,
                                        style: style,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        // Black lattice mask creating individual circular LED dots
                        const RepaintBoundary(
                          child: CustomPaint(
                            painter: _LedMatrixMaskPainter(spacing: 8.0),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),

          // Minimalist LED Sign Controls
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
            decoration: BoxDecoration(
              color: const Color(0xFF0E0E14),
              border: Border(
                top: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _textController,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                  decoration: InputDecoration(
                    hintText: _defaultText,
                    hintStyle: const TextStyle(color: Colors.white38),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.06),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    suffixIcon: _message != _defaultText
                        ? IconButton(
                            icon: const Icon(
                              Icons.refresh_rounded,
                              color: Colors.white54,
                              size: 18,
                            ),
                            onPressed: () {
                              _textController.text = _defaultText;
                              setState(() {
                                _message = _defaultText;
                                _scrollOffset = 0;
                              });
                            },
                          )
                        : null,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _message = value;
                    });
                  },
                ),
                const SizedBox(height: 8),
                // Speed slider
                Row(
                  children: [
                    const Icon(Icons.speed_rounded,
                        color: Colors.white54, size: 18),
                    const SizedBox(width: 8),
                    const SizedBox(
                      width: 68,
                      child: Text(
                        'Velocidad',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ),
                    Expanded(
                      child: Slider(
                        value: _speed,
                        min: 30,
                        max: 300,
                        activeColor: const Color(0xFFFFEA00),
                        inactiveColor: Colors.white.withValues(alpha: 0.16),
                        onChanged: (v) => setState(() => _speed = v),
                      ),
                    ),
                  ],
                ),
                // Font size percentage slider
                Row(
                  children: [
                    const Icon(Icons.format_size_rounded,
                        color: Colors.white54, size: 18),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 68,
                      child: Text(
                        '${_sizePercent.round()}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Slider(
                        value: _sizePercent,
                        min: 50,
                        max: 200,
                        divisions: 15,
                        activeColor: const Color(0xFFFFEA00),
                        inactiveColor: Colors.white.withValues(alpha: 0.16),
                        onChanged: (v) => setState(() => _sizePercent = v),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LedUnlitGridPainter extends CustomPainter {
  const _LedUnlitGridPainter({required this.spacing});

  final double spacing;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF161616);
    final radius = spacing * 0.34;
    for (double y = spacing / 2; y < size.height; y += spacing) {
      for (double x = spacing / 2; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LedUnlitGridPainter oldDelegate) =>
      oldDelegate.spacing != spacing;
}

class _LedMatrixMaskPainter extends CustomPainter {
  const _LedMatrixMaskPainter({required this.spacing});

  final double spacing;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..fillType = PathFillType.evenOdd;
    path.addRect(Offset.zero & size);

    final radius = spacing * 0.34;
    for (double y = spacing / 2; y < size.height; y += spacing) {
      for (double x = spacing / 2; x < size.width; x += spacing) {
        path.addOval(Rect.fromCircle(center: Offset(x, y), radius: radius));
      }
    }

    canvas.drawPath(path, Paint()..color = Colors.black);
  }

  @override
  bool shouldRepaint(covariant _LedMatrixMaskPainter oldDelegate) =>
      oldDelegate.spacing != spacing;
}
