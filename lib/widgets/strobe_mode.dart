import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:torch_light/torch_light.dart';

/// Minimalist LED Strobe mode using the device flashlight (Android) and/or screen.
class StrobeMode extends StatefulWidget {
  const StrobeMode({super.key});

  @override
  State<StrobeMode> createState() => _StrobeModeState();
}

class _StrobeModeState extends State<StrobeMode> {
  Timer? _timer;
  bool _isRunning = false;
  bool _isLit = false;
  double _hz = 6.0;
  bool _hasHardwareTorch = false;
  bool _screenFlash = kIsWeb;

  @override
  void initState() {
    super.initState();
    _checkTorch();
  }

  Future<void> _checkTorch() async {
    if (kIsWeb) return;
    try {
      final available = await TorchLight.isTorchAvailable();
      if (mounted) {
        setState(() {
          _hasHardwareTorch = available;
          if (!available) _screenFlash = true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _hasHardwareTorch = false;
          _screenFlash = true;
        });
      }
    }
  }

  void _toggleStrobe() {
    if (_isRunning) {
      _stopStrobe();
    } else {
      _startStrobe();
    }
  }

  void _startStrobe() {
    _timer?.cancel();
    setState(() {
      _isRunning = true;
      _isLit = true;
    });
    _setHardwareTorch(true);
    _scheduleTimer();
  }

  void _scheduleTimer() {
    _timer?.cancel();
    final halfPeriodMs = (500 / _hz).round().clamp(30, 1000);
    _timer = Timer.periodic(Duration(milliseconds: halfPeriodMs), (_) {
      if (!mounted || !_isRunning) return;
      final next = !_isLit;
      setState(() => _isLit = next);
      _setHardwareTorch(next);
    });
  }

  void _stopStrobe() {
    _timer?.cancel();
    _timer = null;
    _setHardwareTorch(false);
    if (mounted) {
      setState(() {
        _isRunning = false;
        _isLit = false;
      });
    }
  }

  Future<void> _setHardwareTorch(bool on) async {
    if (kIsWeb || !_hasHardwareTorch) return;
    try {
      if (on) {
        await TorchLight.enableTorch();
      } else {
        await TorchLight.disableTorch();
      }
    } catch (_) {
      // Ignore transient camera/torch errors during rapid toggling.
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _setHardwareTorch(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showWhiteFlash = _isRunning && _screenFlash && _isLit;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 25),
      color: showWhiteFlash ? Colors.white : const Color(0xFF0A0A0F),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: _toggleStrobe,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 148,
                  height: 148,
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
                              blurRadius: 36,
                              spreadRadius: 4,
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(
                    _isRunning ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                    size: 56,
                    color: showWhiteFlash
                        ? Colors.black
                        : (_isRunning ? Colors.amberAccent : Colors.white70),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                _isRunning ? 'Estroboscopio activo' : 'Toca para iniciar',
                style: TextStyle(
                  color: showWhiteFlash ? Colors.black87 : Colors.white70,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  IconButton(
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
              if (!kIsWeb && _hasHardwareTorch)
                TextButton.icon(
                  onPressed: () => setState(() => _screenFlash = !_screenFlash),
                  icon: Icon(
                    _screenFlash
                        ? Icons.phone_android_rounded
                        : Icons.flashlight_on_rounded,
                    size: 16,
                    color: showWhiteFlash ? Colors.black54 : Colors.white54,
                  ),
                  label: Text(
                    _screenFlash ? 'LED + Pantalla' : 'Solo LED trasero',
                    style: TextStyle(
                      color: showWhiteFlash ? Colors.black54 : Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    kIsWeb
                        ? 'Modo pantalla en PWA · LED físico disponible en Android'
                        : 'Flash físico no detectado · usando pantalla',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: showWhiteFlash ? Colors.black45 : Colors.white38,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
