import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Dot-matrix scrolling LED sign mode inspired by classic LED boards.
/// Supports both portrait and landscape orientations (tap the LED board or
/// toggle button to hide/show controls for maximum visibility in landscape),
/// plus speed, font size percentage, and LED matrix brightness controls.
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
  double _brightnessPercent = 100.0; // 10% to 100%
  bool _showControls = true;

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
    final b = (_brightnessPercent / 100.0).clamp(0.1, 1.0);
    final litColor = Color.lerp(
      const Color(0xFF242000),
      const Color(0xFFFFEA00),
      b,
    )!;
    final glowColor = const Color(0xFFFFD600).withValues(alpha: b * 0.95);

    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w900,
      color: litColor,
      letterSpacing: 4,
      height: 1.0,
      shadows: [
        Shadow(color: glowColor, blurRadius: 3 + (13 * b)),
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

  Widget _buildTextField() {
    return TextField(
      controller: _textController,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        hintText: _defaultText,
        hintStyle: const TextStyle(color: Colors.white38),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 9,
        ),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.06),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        suffixIconConstraints: const BoxConstraints(
          minHeight: 32,
          minWidth: 36,
        ),
        suffixIcon: _message != _defaultText
            ? IconButton(
                padding: EdgeInsets.zero,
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
    );
  }

  Widget _buildSliderRow({
    required IconData icon,
    required String label,
    required double value,
    required double min,
    required double max,
    int? divisions,
    required ValueChanged<double> onChanged,
    bool emphasizeLabel = false,
  }) {
    return Row(
      children: [
        Icon(icon, color: Colors.white54, size: 17),
        const SizedBox(width: 6),
        SizedBox(
          width: 76,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                color: emphasizeLabel ? Colors.white : Colors.white70,
                fontSize: 12,
                fontWeight: emphasizeLabel ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            activeColor: const Color(0xFFFFEA00),
            inactiveColor: Colors.white.withValues(alpha: 0.16),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = _ledTextStyle();
    _measureText(style);
    final display = _message.trim().isEmpty ? _defaultText : _message;
    final loopWidth = _textWidth + 120.0;

    return Container(
      color: Colors.black,
      child: LayoutBuilder(
        builder: (context, outerConstraints) {
          final isCompactHeight = outerConstraints.maxHeight < 500;
          final useTwoColumnControls =
              isCompactHeight || outerConstraints.maxWidth >= 600;

          final speedRow = _buildSliderRow(
            icon: Icons.speed_rounded,
            label: 'Velocidad',
            value: _speed,
            min: 30,
            max: 300,
            onChanged: (v) => setState(() => _speed = v),
          );

          final sizeRow = _buildSliderRow(
            icon: Icons.format_size_rounded,
            label: '${_sizePercent.round()}%',
            value: _sizePercent,
            min: 50,
            max: 200,
            divisions: 15,
            emphasizeLabel: true,
            onChanged: (v) => setState(() => _sizePercent = v),
          );

          final brightnessRow = _buildSliderRow(
            icon: Icons.wb_sunny_rounded,
            label: 'Brillo ${_brightnessPercent.round()}%',
            value: _brightnessPercent,
            min: 10,
            max: 100,
            divisions: 18,
            onChanged: (v) => setState(() => _brightnessPercent = v),
          );

          return Column(
            children: [
              // LED Dot-Matrix Board (tap to hide/show controls for fullscreen sign)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    FocusScope.of(context).unfocus();
                    setState(() => _showControls = !_showControls);
                  },
                  child: ClipRect(
                    child: LayoutBuilder(
                      builder: (context, boardConstraints) {
                        final boardWidth = boardConstraints.maxWidth;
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
                            Stack(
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
                                        overflow: TextOverflow.visible,
                                        style: style,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            // Black lattice mask creating individual circular LED dots
                            const RepaintBoundary(
                              child: CustomPaint(
                                painter: _LedMatrixMaskPainter(spacing: 8.0),
                              ),
                            ),
                            // Subtle toggle button to hide/show controls
                            Positioned(
                              top: isCompactHeight ? 8 : 14,
                              right: 12,
                              child: SafeArea(
                                bottom: false,
                                child: Material(
                                  color: Colors.black.withValues(alpha: 0.55),
                                  shape: const CircleBorder(),
                                  child: IconButton(
                                    visualDensity: VisualDensity.compact,
                                    tooltip: _showControls
                                        ? 'Ocultar controles'
                                        : 'Mostrar controles',
                                    icon: Icon(
                                      _showControls
                                          ? Icons.fullscreen_rounded
                                          : Icons.tune_rounded,
                                      color: Colors.white70,
                                      size: 20,
                                    ),
                                    onPressed: () => setState(
                                      () => _showControls = !_showControls,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),

              // Minimalist LED Sign Controls
              if (_showControls)
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(
                    16,
                    isCompactHeight ? 8 : 12,
                    16,
                    isCompactHeight ? 54 : 86,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0E0E14),
                    border: Border(
                      top: BorderSide(
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 760),
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 3,
                            overlayShape: const RoundSliderOverlayShape(
                              overlayRadius: 14,
                            ),
                            thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 7,
                            ),
                          ),
                          child: useTwoColumnControls
                              ? Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(child: _buildTextField()),
                                        const SizedBox(width: 14),
                                        Expanded(child: brightnessRow),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        Expanded(child: speedRow),
                                        const SizedBox(width: 14),
                                        Expanded(child: sizeRow),
                                      ],
                                    ),
                                  ],
                                )
                              : Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _buildTextField(),
                                    const SizedBox(height: 6),
                                    speedRow,
                                    sizeRow,
                                    brightnessRow,
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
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
