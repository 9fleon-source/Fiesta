import 'package:flutter/material.dart';

/// Fullscreen gradual RGB spectrum party light mode.
/// Always starts from the exact same color (hue 0° = Red) when "Iniciar" is
/// pressed so multiple phones can synchronize by tapping at the same time.
class PartyRgbMode extends StatefulWidget {
  const PartyRgbMode({super.key});

  @override
  State<PartyRgbMode> createState() => _PartyRgbModeState();
}

class _PartyRgbModeState extends State<PartyRgbMode>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  double _speed = 1.0;
  bool _isRunning = false;
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );
  }

  void _startSynced() {
    final durationMs = (8000 / _speed).round().clamp(1200, 30000);
    _controller.duration = Duration(milliseconds: durationMs);
    _controller.reset(); // Always begin at hue 0° (pure Red)
    _controller.repeat();
    setState(() => _isRunning = true);
  }

  void _stop() {
    _controller.stop();
    _controller.reset();
    setState(() {
      _isRunning = false;
      _showControls = true;
    });
  }

  void _updateSpeed(double newSpeed) {
    setState(() => _speed = newSpeed);
    final durationMs = (8000 / newSpeed).round().clamp(1200, 30000);
    if (_isRunning) {
      final currentProgress = _controller.value;
      _controller.duration = Duration(milliseconds: durationMs);
      _controller.forward(from: currentProgress);
      _controller.repeat();
    } else {
      _controller.duration = Duration(milliseconds: durationMs);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (_isRunning) {
          setState(() => _showControls = !_showControls);
        }
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final hue = (_controller.value * 360.0) % 360.0;
          final primaryColor = HSVColor.fromAHSV(1.0, hue, 1.0, 1.0).toColor();
          final secondaryColor =
              HSVColor.fromAHSV(1.0, (hue + 45.0) % 360.0, 1.0, 0.92).toColor();

          return Container(
            decoration: _isRunning
                ? BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [primaryColor, secondaryColor],
                    ),
                  )
                : const BoxDecoration(color: Color(0xFF0A0A0F)),
            child: child,
          );
        },
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxHeight < 460;
            final buttonSize = compact ? 92.0 : 136.0;

            return Column(
              children: [
                Expanded(
                  child: !_isRunning
                      ? Center(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.only(top: compact ? 44 : 56),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GestureDetector(
                                  onTap: _startSynced,
                                  child: Container(
                                    width: buttonSize,
                                    height: buttonSize,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFFFF0000),
                                          Color(0xFFFF6A00),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.redAccent
                                              .withValues(alpha: 0.4),
                                          blurRadius: 28,
                                          spreadRadius: 3,
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      Icons.play_arrow_rounded,
                                      size: buttonSize * 0.48,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                SizedBox(height: compact ? 10 : 16),
                                Text(
                                  'Iniciar Fiesta RGB',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: compact ? 15 : 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Todos inician en rojo al pulsar al tiempo',
                                  style: TextStyle(
                                    color: Colors.white54,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                AnimatedOpacity(
                  opacity: _showControls ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: IgnorePointer(
                    ignoring: !_showControls,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            20,
                            0,
                            20,
                            compact ? 58 : 96,
                          ),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: compact ? 4 : 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.16),
                              ),
                            ),
                            child: Row(
                              children: [
                                if (_isRunning)
                                  IconButton(
                                    onPressed: _stop,
                                    visualDensity: compact
                                        ? VisualDensity.compact
                                        : VisualDensity.standard,
                                    tooltip: 'Detener y reiniciar',
                                    icon: const Icon(
                                      Icons.stop_rounded,
                                      color: Colors.white,
                                    ),
                                  )
                                else
                                  const Padding(
                                    padding: EdgeInsets.only(left: 6, right: 8),
                                    child: Icon(
                                      Icons.palette_rounded,
                                      color: Colors.white70,
                                      size: 18,
                                    ),
                                  ),
                                Text(
                                  '${_speed.toStringAsFixed(1)}x',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Expanded(
                                  child: Slider(
                                    value: _speed,
                                    min: 0.3,
                                    max: 4.0,
                                    activeColor: Colors.white,
                                    inactiveColor:
                                        Colors.white.withValues(alpha: 0.25),
                                    onChanged: _updateSpeed,
                                  ),
                                ),
                              ],
                            ),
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
      ),
    );
  }
}
