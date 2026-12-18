import 'dart:async';

import 'package:flutter/material.dart';

import '../utils/torch_controller.dart';

/// Minimalist LED Strobe mode prioritizing the physical device flashlight
/// (on both Android APK and supported mobile PWA browsers) and automatically
/// falling back to screen flashes whenever the flashlight is unavailable.
class StrobeMode extends StatefulWidget {
  const StrobeMode({super.key});

  @override
  State<StrobeMode> createState() => _StrobeModeState();
}

class _StrobeModeState extends State<StrobeMode> {
  final TorchController _torch = TorchController();

  Timer? _timer;
  bool _isRunning = false;
  bool _isLit = false;
  double _hz = 6.0;

  bool _hardwareTorchActive = false;
  bool _hardwareSupportedHint = false;
  bool _alsoFlashScreen = false;
  bool _acquiringTorch = false;

  @override
  void initState() {
    super.initState();
    _probeInitialTorch();
  }

  Future<void> _probeInitialTorch() async {
    final available = await _torch.checkInitialAvailability();
    if (mounted) {
      setState(() => _hardwareSupportedHint = available);
    }
  }

  bool get _useScreenFlash =>
      !_hardwareTorchActive || _alsoFlashScreen || _acquiringTorch;

  void _toggleStrobe() {
    if (_isRunning) {
      _stopStrobe();
    } else {
      _startStrobe();
    }
  }

  Future<void> _startStrobe() async {
    _timer?.cancel();
    setState(() {
      _isRunning = true;
      _isLit = true;
      _acquiringTorch = true;
    });
    _scheduleTimer();

    final acquired = await _torch.acquireAndTurnOn();
    if (!mounted || !_isRunning) {
      await _torch.release();
      return;
    }

    setState(() {
      _acquiringTorch = false;
      _hardwareTorchActive = acquired;
      if (acquired) {
        _hardwareSupportedHint = true;
      }
    });

    if (acquired) {
      _torch.setTorchState(_isLit, onHardwareLost: _handleHardwareLost);
    }
  }

  void _handleHardwareLost() {
    if (!mounted) return;
    setState(() {
      _hardwareTorchActive = false;
    });
  }

  void _scheduleTimer() {
    _timer?.cancel();
    final halfPeriodMs = (500 / _hz).round().clamp(25, 1000);
    _timer = Timer.periodic(Duration(milliseconds: halfPeriodMs), (_) {
      if (!mounted || !_isRunning) return;
      final next = !_isLit;
      setState(() => _isLit = next);
      if (_hardwareTorchActive) {
        _torch.setTorchState(next, onHardwareLost: _handleHardwareLost);
      }
    });
  }

  void _stopStrobe() {
    _timer?.cancel();
    _timer = null;
    _torch.release();
    if (mounted) {
      setState(() {
        _isRunning = false;
        _isLit = false;
        _hardwareTorchActive = false;
        _acquiringTorch = false;
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _torch.release();
    super.dispose();
  }

  Widget _buildPowerButton({
    required double size,
    required bool showWhiteFlash,
  }) {
    return GestureDetector(
      onTap: _toggleStrobe,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _isRunning
              ? Colors.amber.withValues(alpha: 0.22)
              : Colors.white.withValues(alpha: 0.06),
          border: Border.all(
            color: _isRunning
                ? Colors.amberAccent
                : Colors.white.withValues(alpha: 0.22),
            width: 2.5,
          ),
          boxShadow: _isRunning
              ? [
                  BoxShadow(
                    color: Colors.amberAccent.withValues(alpha: 0.35),
                    blurRadius: 32,
                    spreadRadius: 3,
                  ),
                ]
              : null,
        ),
        child: Icon(
          _isRunning ? Icons.flash_on_rounded : Icons.flash_off_rounded,
          size: size * 0.38,
          color: showWhiteFlash
              ? Colors.black
              : (_isRunning ? Colors.amberAccent : Colors.white70),
        ),
      ),
    );
  }

  Widget _buildControlsColumn({required bool showWhiteFlash, required bool compact}) {
    final statusText = _isRunning
        ? (_hardwareTorchActive
            ? 'Linterna LED activa'
            : 'Estroboscopio en pantalla activo')
        : (_hardwareSupportedHint
            ? 'Toca para iniciar con flash LED'
            : 'Toca para iniciar');

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          statusText,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: showWhiteFlash ? Colors.black87 : Colors.white70,
            fontSize: compact ? 14 : 15,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: compact ? 10 : 20),
        Row(
          children: [
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: _hz > 1
                  ? () {
                      setState(() => _hz = (_hz - 1).clamp(1.0, 20.0));
                      if (_isRunning) _scheduleTimer();
                    }
                  : null,
              icon: Icon(
                Icons.remove_circle_outline_rounded,
                color: showWhiteFlash ? Colors.black54 : Colors.white70,
              ),
            ),
            Text(
              '${_hz.toStringAsFixed(0)} Hz',
              style: TextStyle(
                color: showWhiteFlash ? Colors.black87 : Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            Expanded(
              child: Slider(
                value: _hz,
                min: 1,
                max: 20,
                divisions: 19,
                activeColor: Colors.amberAccent,
                inactiveColor: showWhiteFlash
                    ? Colors.black26
                    : Colors.white.withValues(alpha: 0.18),
                onChanged: (value) {
                  setState(() => _hz = value);
                  if (_isRunning) _scheduleTimer();
                },
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: _hz < 20
                  ? () {
                      setState(() => _hz = (_hz + 1).clamp(1.0, 20.0));
                      if (_isRunning) _scheduleTimer();
                    }
                  : null,
              icon: Icon(
                Icons.add_circle_outline_rounded,
                color: showWhiteFlash ? Colors.black54 : Colors.white70,
              ),
            ),
          ],
        ),
        if (_hardwareTorchActive || (!_isRunning && _hardwareSupportedHint))
          TextButton.icon(
            onPressed: () =>
                setState(() => _alsoFlashScreen = !_alsoFlashScreen),
            icon: Icon(
              _alsoFlashScreen
                  ? Icons.phone_android_rounded
                  : Icons.flashlight_on_rounded,
              size: 16,
              color: showWhiteFlash ? Colors.black54 : Colors.white54,
            ),
            label: Text(
              _alsoFlashScreen ? 'Flash LED + Pantalla' : 'Solo Flash LED',
              style: TextStyle(
                color: showWhiteFlash ? Colors.black54 : Colors.white54,
                fontSize: 12,
              ),
            ),
          )
        else if (_isRunning && !_acquiringTorch)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Flash físico no disponible · usando pantalla',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: showWhiteFlash ? Colors.black45 : Colors.white38,
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final showWhiteFlash = _isRunning && _useScreenFlash && _isLit;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 25),
      color: showWhiteFlash ? Colors.white : const Color(0xFF0A0A0F),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compactHeight = constraints.maxHeight < 460;
            final isLandscapeWide =
                compactHeight && constraints.maxWidth >= 500;

            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  24,
                  compactHeight ? 44 : 64,
                  24,
                  compactHeight ? 56 : 84,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isLandscapeWide ? 600 : 420,
                  ),
                  child: isLandscapeWide
                      ? Row(
                          children: [
                            _buildPowerButton(
                              size: 108,
                              showWhiteFlash: showWhiteFlash,
                            ),
                            const SizedBox(width: 28),
                            Expanded(
                              child: _buildControlsColumn(
                                showWhiteFlash: showWhiteFlash,
                                compact: true,
                              ),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildPowerButton(
                              size: compactHeight ? 104 : 144,
                              showWhiteFlash: showWhiteFlash,
                            ),
                            SizedBox(height: compactHeight ? 12 : 20),
                            _buildControlsColumn(
                              showWhiteFlash: showWhiteFlash,
                              compact: compactHeight,
                            ),
                          ],
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
